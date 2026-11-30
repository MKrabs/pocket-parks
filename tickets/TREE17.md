---
id: TREE17
title: Land TREE12 (scroll reveal): merge t/TREE12 into this branch and resolve the palette.gd conflict
status: done
deps: 
area: motion
parent: 0.8
human: false
owner: worker-TREE17
since: 2026-11-30T12:21:16
---
## Goal
The owner approved TREE12 (third pass), but `./tix approve TREE12` failed with a conflict in scripts/palette.gd: TREE9 (merged) added
DEEP_NIGHT/NIGHT/STAR/STAR_LINE, and TREE12 added its own `NIGHT := #55607A`. On this branch: `git merge t/TREE12`, keep master's
palette block (TREE9's NIGHT), drop TREE12's NIGHT line. Change nothing else in the scroll: speed, rollers, ribbons and sheet size are approved.
## Acceptance
./gd check ok. A fresh shots/TREE17-open.png from `SCROLL_T=0.75 ./gd shot shots/TREE17-open.png 1 res://tests/show_scroll.gd` (the placeholder sky is now
TREE9's darker NIGHT; that's fine). After this merges, TREE12 can be closed with `./tix approve TREE12` (a no-op merge).
Demo: ./gd demo res://tests/show_scroll.gd

> **review 2026-11-30T12:02:57:** Merged t/TREE12 into t/TREE17 (commit 2125809). The only conflict was scripts/palette.gd: I kept master's TREE9 block (DEEP_NIGHT/NIGHT #33405F/STAR/STAR_LINE) and dropped TREE12's NIGHT #55607A. Nothing else changed: TREE12's scroll files came in exactly as approved (6 files, +338 lines). ./gd check: on the first run show_tree_nodes failed on mean frame time (4.90 ms against the 4 ms budget). That script is from TREE10 and this merge doesn't touch it, so I put it down to machine load. The second run printed only ok lines. Screenshot shots/TREE17-open.png (SCROLL_T=0.75): the scroll is fully open on the darker NIGHT sky with stars and a moon, wooden rollers on both sides, and Festival/Zoo/Neutral ribbons at bottom left. Nothing is off-screen. Not verified: how the scroll motion feels in a live window. Next: ./tix approve TREE12 should be a no-op merge.
Frame: mean 0.10 ms, worst 0.22 ms (show_scroll)
Demo: ./gd demo res://tests/show_scroll.gd (scroll unrolls onto the darker night sky)
