---
id: TF2
title: Claim effects off screen: the tree map zooms out to follow them, then settles back
status: done
deps: 
area: ui
parent: tree
human: false
owner: worker-TF2
since: 2026-12-11T15:29:34
---
## Goal
From GATE7 → Tree feel: when a claim's fuse sparks and newly opened nodes land outside the view, the camera should zoom
out to follow them, like the map unlock in a platformer world map, then return.
1. On claim, work out the rect of everything the animation touches (the claimed node, the fuses, the children that open
   or appear). If it doesn't fit the view, zoom out and pan just enough to show it (respect the 0.5× zoom floor), play
   the animation, then ease back to the previous view.
2. If it all fits, the camera doesn't move.
3. Queued claims (made outside the tree, played when it opens) follow the same rule.

## Acceptance
- The "does it fit / what view shows it" maths is a pure function with a test.
- A show script that claims a node whose children sit off screen. Screenshot before, at the widest point, and after.
- `./gd check` passes.

## Guesses allowed
Margins, the timing of the zoom against the fuse, whether a node card closes first.

> **review 2026-12-03T00:36:41:** Built: on a claim, TreeScreen._play takes the rect of the claimed node plus every node whose state changes (opened children and newly shown ones; the fuses and knots lie between them), pads it by 60 map px and asks the pure TreeScreen.follow_view(pan, zoom, rect, sky, view) for a view. If the rect is already in the sky, the view is unchanged and the camera doesn't move. If not, it zooms out around the same centre just far enough. Only if that would go below the 0.5x floor does it hold at 0.5 and pan the least it needs (or centre on the rect if even 0.5 can't fit it). The map glides there in 0.6 s (TreeMotion.FOLLOW_TIME, done before the spark reaches the lock at 1.0 s). At CLAIM_END it eases back over 0.8 s (FOLLOW_BACK) to the view from before. Queued claims go through the same _play, so they follow the same rule. A second claim during the ease-back starts from the original view, not from halfway (_home). open() clears _home.
Files: scripts/tree_screen.gd (follow_view, _glide_view, _home, the hook in _play and at claim end), scripts/tree_motion.gd (2 timing consts), tests/test_tree_follow.gd (fits = no move; off to one side = zooms to 540/800 around the same centre; both sides = 0.5; past the floor = pans; huge = centred), tests/show_tree_follow.gd, CHANGELOG.md.
./gd check: every test ok, including test_tree_follow. show_tree_follow mean 0.61 ms. Three show scripts fail the frame budget: show_habitat_card, show_habitat_items, show_specialty_card. They fail on master without this change too (re-timed with my work set aside: 4.03 / 5.52 / 4.99 ms mean), so it isn't from this ticket. They belong in PERF3 Slowdowns; I didn't add them because workers don't edit tickets/.
Screenshots (shots/TF2-1/2/5.png): at 1 s, Your park zoomed in at 1.8x, Level 3 glowing near the top and its shed child off screen. At 2 s, the widest point: zoomed out (about 1x) with the shed's breaking lock and the two newly shown nodes past it in view. At 5 s, back on the exact 1.8x view from before.
Guesses: the card already closes on claim (unchanged). It zooms first and pans only at the floor, so it reads as a zoom-out like the ticket title, not a sideways pan. The pad is 60 px. Zoom and pan tween in parallel (cubic in-out), not as a zoom about a fixed point. The hub (where the claim's point flies) isn't in the rect.
Not verified: how it feels live, or what happens if you drag the map mid-follow (the tween wins until it ends).
Frame: mean 0.61 ms, worst 1.19 ms (show_tree_follow)
Demo: ./gd demo res://tests/show_tree_follow.gd (at 1 s Level 3 is claimed; the map zooms out to show the shed opening and the nodes behind it, then eases back to the zoomed-in view; loops every 6 s)

> **todo 2026-12-04T14:23:23:** Owner: timing is right, dragging during the follow works, but the zoom centre is off to the north. Notes: follow_view zooms around map pan, which shows at the viewport centre (map._view()/2, StarMap._apply), but the sky (the scroll's visible area) is not centred in the viewport, so the zoom pivots north of the sky's middle. Pivot on the sky centre (sky.global_position + sky.size/2) instead, in both follow_view and the ease back, and add a test case where sky is offset from the viewport. Keep FOLLOW_TIME 0.6 / FOLLOW_BACK 0.8 and the zoom-first behaviour. Re-shoot before/widest/after.

> **review 2026-12-04T14:29:58:** Fix for the review note (zoom centre off to the north): follow_view now zooms around the map point under the sky's centre (sky.get_center()), not around map.pan (the viewport centre). It still zooms first and pans only at the 0.5x floor, and it still clamps around the sky centre. _glide_view (used for both the follow and the ease back) now tweens the map point at the sky centre and the zoom from 0 to 1, and derives pan = m - d/zoom each step, so the sky centre stays the pivot all the way through the glide, not just at the end points. FOLLOW_TIME 0.6 and FOLLOW_BACK 0.8 are unchanged.
Files: scripts/tree_screen.gd (follow_view, _glide_view), tests/test_tree_follow.gd (new: a sky offset 60 px below the viewport centre; the zoom-out keeps the map point at the sky centre fixed on screen and shows the rect; the fits case doesn't move).
./gd check: every test ok, including test_tree_follow. show_tree_follow ok. Three other show scripts fail the frame budget: show_builder_xp 4.8, show_habitat_items 5.0, show_janitors 6.3 ms mean. This change doesn't touch them, and the set that fails changes from run to run (machine load), so it isn't from this ticket.
Screenshots shots/TF2-1/2/5.png: at 1 s, zoomed in with Level 3 glowing at the top. At 2 s, the widest point: zoomed out with the shed's lock and the nodes past it in view. At 5 s, back on the same view. In the headless shot the sky happens to be centred in the viewport (128..1152 x 70..650), so the stills look the same as before. The offset case is covered by the test, not by a picture.
Not verified: how it feels live in a window where the sky sits off centre.
Frame: mean 0.78 ms, worst 1.20 ms (show_tree_follow)
Demo: ./gd demo res://tests/show_tree_follow.gd (at 1 s Level 3 is claimed; the map zooms out around the sky's middle to show the shed opening, then eases back; loops every 6 s)

> **todo 2026-12-04T17:25:11:** Owner: the camera must centre on what it shows. Checked in a real window: anchors and data are correct (Level 3 at map (471,90), pan (493,198), zoom 1.8 -> screen (600,166), matches). The fault is the rule: follow_view keeps the sky-centre point fixed and only zooms, so with all touched nodes above it, it zooms 1.8 -> 0.96 and never pans; the tree stays squeezed in a corner, 3/4 of the sky empty. Replace zoom-first: zoom out only as far as needed (never past 0.5x) AND pan so the rect of the claim's nodes is centred in the sky (it should land near 1.5x here). If the rect already fits, still don't move. Ease back to the view from before as now. A drag or wheel during the follow cancels the follow and the ease back (now the glide overwrites the drag every frame). Demo: start with Level 3 centred at 1.8x so its children are naturally off screen, no sideways 'away' offset (that start is what looks off centre). Test: the followed rect's centre lands on the sky centre, also with an offset sky. Verify in a real window with mouse input (./gd demo, e.g. xvfb + xdotool), not only headless; report the window's worst frame (owner saw 17-21 ms).

> **review 2026-12-04T17:35:15:** Fix for the review note (camera must centre on what it shows; drag/wheel must cancel). New rule in the pure TreeScreen.follow_view: if the claim's rect (claimed node + every node whose state changes, padded 60 map px) already shows in the sky, nothing moves. If not, the rect is centred on the sky's centre (sky.get_center(), so an offset sky works) at zoom = min(current, sky/rect per axis), clamped to 0.5x. It never zooms in. The zoom-first rule is gone. _glide_view (sky-centre pivot, FOLLOW_TIME 0.6 / FOLLOW_BACK 0.8) and the ease back to the view from before are unchanged. Drag/wheel: StarMap has a new signal 'handled', sent on a hand drag, pan or zoom. It kills the running glide (so the glide no longer overwrites the drag), and TreeScreen clears _home on it, so no ease back happens. Demo: starts with Level 3 in the sky's middle at 1.8x, no sideways 'away' offset.
Files: scripts/tree_screen.gd (follow_view, handled hook), scripts/star_map.gd (handled signal, _by_hand), tests/test_tree_follow.gd (fits = no move, also when zoomed in; the owner's case 'above, at 1.8x' = rect centre lands on the sky centre; too wide = 0.72x and centred; past the floor = 0.5 and centred; offset sky = centred on the sky, not the viewport; offset sky that fits = no move), tests/show_tree_follow.gd, CHANGELOG.md (reworded).
./gd check: all ok, nothing failing on this run.
Real window (xvfb + xdotool, ./gd demo's command, with temporary logs that are now removed): claim 1 untouched: pan (471,90) to (595,22) at 1.8x, then eases back to (471,90). Claim 2: a drag 0.39 s into the follow killed the glide. At claim end the map was where the drag left it, (506,1), with no ease back (screenshot confirms). Claim 3: a wheel tick 0.27 s into the ease back stopped it.
Screenshots shots/TF2-1/2/5.png: at 1 s, Level 3 is centred and glowing, the shed is top right, half cut off. At 2 s, the widest point: the shed's lock and the new nodes past it are centred in the sky. At 5 s, back on the start view.
A difference from the note: here the rect (367x255 map px, padded) fits at 1.8x once centred (661x459 screen px against a 1024x580 sky), so in a 1280x720 window it only pans and stays at 1.8, not about 1.5x. It zooms out only where centring alone can't fit the rect (a smaller window, or wider claims, which the tests cover). If you want it to land at about 1.5x anyway, it needs a bigger pad or a cap on zoom during a follow. That's your call.
Frame (window): under xvfb it's software GL (llvmpipe): 38-48 fps, worst 31-42 ms, with a 117 ms spike at the loop's _build reset. That machine isn't comparable to your 17-21 ms, so I couldn't measure the real-GPU worst frame. Headless budget below.
Guesses: a keyboard pan (arrows, through IsoCamera) also counts as by hand. KEY_HOME / double-click center_on don't cancel _home (unchanged).
Frame: mean 0.94 ms, worst 2.31 ms (show_tree_follow)
Demo: ./gd demo res://tests/show_tree_follow.gd (at 1 s Level 3 is claimed; the map glides so the shed and the nodes past it sit in the sky's middle, then eases back. Drag or scroll during it: the map stays where you put it. Loops every 6 s)

> **owner 2026-12-11:** Approved as built: the follow pans only when centring alone fits (stays at 1.8x, no forced zoom-out); keyboard pan cancels the follow like drag/wheel; Home/double-click don't.

> **todo 2026-12-11T14:50:41:** Owner approved the behaviour as built; only the merge failed. Rebase t/TF2 on master and resolve the conflict in scripts/tree_screen.gd, keeping master's changes plus follow_view, _glide_view, _home and the map.handled hook. No behaviour changes: pan-only when centring fits (stays 1.8x), FOLLOW_TIME 0.6 / FOLLOW_BACK 0.8, drag/wheel/keyboard cancel, Home/double-click don't. Re-run ./gd check and hand back.

> **review 2026-12-11T14:55:02:** Rebased t/TF2 on master (a441423). The only conflict was in scripts/tree_screen.gd, in the const and var blocks: kept master's card consts, _card_tw, _card_side, _mid_y, _pan_home and _bump_pin, plus FOLLOW_PAD and _home. follow_view, _glide_view and the map.handled hook came through untouched. No behaviour change to the follow: it pans only when centring alone fits (stays at 1.8x), FOLLOW_TIME 0.6 / FOLLOW_BACK 0.8, drag, wheel and keyboard cancel it, Home and double-click don't.
One merge interaction fixed (commit b31ecdb, 4 lines): master's card now pans the map aside when it opens and pans it back when it closes (_pan_home, center_on tween). A claim closes the card and then calls _play, which read map.pan in the middle of that pan back. When a follow then started, it killed that tween and later eased back to the card-shifted view. claim() now passes _play the pan the card closes back to (pan0), so the follow starts from that pan and eases back to it. When nothing needs following, the card's own pan back runs as on master.
Files: scripts/tree_screen.gd.
./gd check: every line ok, including test_tree_follow and show_tree_follow.
Screenshots shots/TF2-1/2/5.png: at 1 s, Level 3 centred at 1.8x with the shed half off screen at the top right. At 2 s, panned so the shed's lock and the new nodes past it are in view. At 5 s, back on the start view. Same as the approved build.
Not verified: claiming from an open card in a live window (the show script claims without a card). The pan0 fix is reasoned from the code, not watched.
Frame: mean 0.38 ms, worst 0.49 ms (show_tree_follow)
Demo: ./gd demo res://tests/show_tree_follow.gd (at 1 s Level 3 is claimed; the map glides so the shed and the nodes past it are in the sky's middle, then eases back. A drag or scroll during it leaves the map where you put it. Loops every 6 s)

> **todo 2026-12-11T15:01:23:** Owner: go back to the earlier follow rule from 55a169f. On a claim whose nodes don't fit, zoom out around the sky's centre (sky.get_global_rect().get_center()) just far enough to show the rect, and pan only when the 0.5x floor stops the zoom. No centring pan. The map glides there and then holds still while the fuse and the opening play, then eases back to the view from before. Keep: FOLLOW_TIME 0.6 / FOLLOW_BACK 0.8, FOLLOW_PAD 60, the 'fits = no move' rule, drag/wheel/keyboard cancelling the follow and the ease back (StarMap.handled), Home/double-click not cancelling it, and the pan0 card fix from b31ecdb (start from and ease back to the pan the card closes back to). Notes: put follow_view back to the 55a169f version (zoom-first around the sky centre, offset-sky test) and keep b188221's cancel tests. Update test_tree_follow (the 'above at 1.8x' case now zooms out around the sky centre and doesn't centre the rect) and the CHANGELOG line. The demo keeps Level 3 centred at 1.8x with no sideways offset, so the zoom-out is visible. Re-shoot before/widest/after.

> **review 2026-12-11T15:03:56:** Went back to the follow rule from 55a169f, as asked. If the claim's rect (the claimed node plus every node whose state changes, padded by FOLLOW_PAD 60) already shows in the sky, nothing moves. If not, TreeScreen.follow_view zooms out around the sky's centre (sky.get_global_rect().get_center()) just far enough to show it. It pans only when the 0.5x floor stops the zoom, and centres on the rect only if even 0.5x can't fit it. The centring pan is gone. Kept as they were: _glide_view (sky-centre pivot, FOLLOW_TIME 0.6 / FOLLOW_BACK 0.8), the ease back to the view from before, StarMap.handled (a drag, wheel or keyboard pan cancels the follow and the ease back; Home and double-click don't), and the pan0 card fix from b31ecdb.
Files: scripts/tree_screen.gd (follow_view body and doc comment, restored from 55a169f), tests/test_tree_follow.gd (55a169f's cases: fits = no move, off to the right = 540/800 around the same centre, both sides = 0.5, at the floor = pans, huge = centred, offset sky zooms around the sky's centre, offset sky that fits = no move; plus the new case 'above at 1.8x': zooms out, keeps the map point at the sky centre fixed on screen, shows the rect and doesn't centre it), tests/show_tree_follow.gd (header comment only; still starts with Level 3 centred at 1.8x, no sideways offset), CHANGELOG.md (line reworded: zooms out just far enough to show them).
b188221 added no separate cancel tests (only the follow_view cases I swapped out), so nothing else needed keeping. Cancelling is unchanged in the code.
./gd check: every line ok, nothing failing.
Screenshots shots/TF2-1/2/5.png: at 1 s, Level 3 is centred at 1.8x and the shed is cut off at the top right. At 2 s (the widest point), zoomed out a bit (about 1.45x) with Level 3 still in the middle; the shed, its lock and the nodes past it are now in view. At 5 s, back on the 1.8x start view.
Not verified: how it feels in a live window, and claiming from an open card live (same as last round).
Frame: mean 0.28 ms, worst 0.30 ms (show_tree_follow)
Demo: ./gd demo res://tests/show_tree_follow.gd (at 1 s Level 3 is claimed; the map zooms out around the sky's middle until the shed and the nodes past it show, holds while the fuse plays, then eases back to 1.8x; loops every 6 s)

> **owner 2026-12-11:** Approved. Follow rule: zoom out around the sky's centre just far enough, pan only at the 0.5x floor, never pan to centre the nodes.
