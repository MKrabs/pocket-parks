---
id: TREE18
title: Chapter switch appear: each edge draws in from its parent node to the child, and the child fades in once its edge arrives
status: done
deps: TREE2
area: motion
parent: 0.8
human: false
owner: worker-TREE18
since: 2026-11-30T14:08:34
---
## Goal
Owner, TREE2 review: the ring-by-ring appear is good. Next, let the lines lead it: an edge draws from the parent node to the child, and the child fades in only after the line reaches it. Reuse TREE11's line draw-in. The disappear stays as it is.

> **review 2026-11-30T14:00:31:** Built: the chapter switch's coming-in half now lets the lines lead. Each line draws from its parent node (or from the hub for ring 0) to the child. The child fades in once its line arrives, and the next ring's lines start from it at that moment, so the lines keep running outward without a pause. The disappear is unchanged (onion_alpha out, ring by ring). Files: scripts/tree_motion.gd (LINE_IN = 0.18 s per ring; pure line_in(order, t), node_in(order, t), appear_time(rings)); scripts/tree_screen.gd (Line.grow draws a lit line or fuse from a toward b; _step_switch's coming-in half sets grow on lines, alpha on dots, and an alpha step on knots); tests/test_tree_motion.gd (line/node/appear timing); tests/test_tree_screen.gd (each dot's alpha matches node_in, and no node is visible before every line into it has fully drawn, checked over 4 switches); CHANGELOG Changed line. Reuse: same idea as TREE11's reveal draw-in (a.lerp(b, k)), but in the line's final style (lit or fuse), not always as an unlit fuse. ./gd check: all ok. show_tree: frame mean 0.67 ms, worst 1.03 ms. Shots (SWITCH=1 show_tree): at 4 s, ring 0's nodes are half faded in and ring 1's lines are drawing outward from them. At 5 s, the inner rings are in, the outer lines are drawn, and the outermost nodes are still fading. Guesses: lines draw at a steady speed (linear), so the chained rings don't stutter. For an all-of knot, the parent→knot lines take the first half of the ring's slot, the knot pops in when they arrive, and knot→child takes the second half. A line that skips rings draws during its child's ring slot. Total appear for 7 rings is 1.56 s (it was 1.14 s). Not verified: the feel at full speed in a window. Frame: mean 0.67 ms, worst 1.03 ms (show_tree)
Demo: SWITCH=1 ./gd demo res://tests/show_tree.gd (every 3 s a chapter switch: the old chapter fades out ring by ring, then the new chapter's lines draw out from the ✦ and each node fades in once its line reaches it)

> **owner 2026-11-30:** Keep LINE_IN 0.18 s per ring (about 1.5 s appear). Knots pop in when their lines arrive (no fade).
