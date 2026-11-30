---
id: TREE11
title: Tree motion: claim pop, firework fuse, lock break, constellation reveal, onion chapter switch
status: done
deps: TREE8, TREE10
area: motion
parent: 0.8
human: false
owner: worker-TREE11
since: 2026-11-30T12:27:49
---
## Goal
Spec: docs/design/game.md → "The park tree" (redesigned 2026-11-30). Read it first. → "Motion" and "Chapter switch". Animations on top of TreeNodeView (TREE10) and TreeLayout.onion (TREE8), using the
Motion kit. Pure timing funcs, tested; a demo that loops: claim → fuse → lock breaks → reveal; chapter switch out/in.

> **review 2026-11-30T12:09:29:** Built: scripts/tree_motion.gd (TreeMotion): pure timing for the claim sequence and the chapter switch. fuse(t) is how far the spark has burnt (0..1). lock_pose(t) gives the shackle lift, drop and alpha. opened(t) and reveal(t) cover the child opening and the new lines drawing in. onion_alpha(order, t, coming_in) and onion_time(rings) drive the switch, with ring order taken from TreeLayout.onion. It also has draw_burning(): the line is lit up to the spark, a fuse cord after it, and a spark star at the burn point. All tuning constants are at the top of the file.
TreeNodeView: _lock became draw_lock(ci, c, lift, a), and draw_node got an optional lock flag so the lock can break as a separate overlay. Motion.bounce got an optional size argument; the claim pop uses Motion.bounce(node, CLAIM_POP=1.25), which is the kit's TRANS_BACK overshoot. The gets glyph flies to the centre ✦ with Motion.fly_to and then Motion.vanish.
tests/test_tree_motion.gd checks that the steps run in order without overlapping (fuse ends when the lock starts, shackle pops before the drop, child opens when the shackle is off, reveal comes after the lock, whole claim under 3 s), that the switch fades outer rings first going out and inner rings first coming in, and the half-switch length.
Also fixed: show_tree_nodes (TREE10) was at a 4.02 ms mean, which fails ./gd check. Its Board redrew about 60 nodes every frame. Now only the 3 claimable nodes redraw per frame: 1.25 ms, same look (shot checked).
./gd check: all ok. show_tree_motion mean 0.19 ms, worst 0.23 ms.
Screenshots of shots/TREE11-*.png: the idle claimable node; mid-fuse with sparks halfway along both cords (the burnt part solid and warm); mid-lock with the shackles lifted off the locks; after the claim with both children open and dotted lines drawing toward the hidden grandchildren; and the switch coming back in with only ring 1 visible beside the ✦.
Could not verify: how it feels in motion (timing and easing are for the owner to tune), and where the gets should land: the ✦ or the HUD.
Guesses (implementation): (1) The claim pop is a bounce to 1.25x, not Motion.pop from zero, so the node never disappears. (2) Grandchildren go from hidden to locked when their line finishes drawing in. (3) The animated parts (per-node sprites, edge nodes, lock overlay) live in the demo for now, because there is no tree screen yet to put them in. The screen ticket can lift them from there. (4) No 'all of' knot in the demo graph. (5) No CHANGELOG line, because the tree isn't reachable by players yet (TREE10 added none either).
Frame: mean 0.19 ms, worst 0.23 ms (show_tree_motion)
Demo: ./gd demo res://tests/show_tree_motion.gd (loops about every 6.5 s: the glowing heart node is claimed, a ✦ flies to the centre, sparks burn along two fuses, both locks pop and drop, the children open, new dotted lines draw in, then the chapter fades out ring by ring from the outside and comes back from the centre)

> **owner 2026-11-30:** Timing approved as is (claim ~2.4 s, ring step 0.14 s). Gets fly to the centre ✦, not the HUD.
