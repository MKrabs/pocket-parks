---
id: TF3
title: Finishing a chapter has a moment: the ribbon gets its crown with a small celebration
status: done
deps: TF1, TF4
area: ui
parent: tree
human: false
owner: worker-TF3
since: 2026-12-11T16:17:49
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

> **review 2026-12-04T17:43:24:** Built: finishing a chapter now plays a moment once the last claim's fuse motion is done. A warm ring runs out from the hub and each node glows as it passes (0.9 s). 'Chapter finished: <title>' fades in over the sky (butter, bold 28, top sixth) and holds about 2.2 s. At 1.1 s the ribbon greys and its crown pops (TRANS_BACK, Motion.POP_TIME). At 1.7 s the next chapter's ribbon pops in (unrolls with overshoot). At 2.4 s the existing onion switch goes to it. It works for every chapter.
How it fires: TreeScreen.finishes(before, after, id) is true when the claim moves a chapter from not finished to finished. A load replays no claim, so it never fires again after one. A claim made from a pin card plays its moment when the tree next opens: until then the tabs show the tree as it was before that claim. Ribbon clicks and node clicks are ignored while the moment plays.
Files: scripts/tree_screen.gd (Glow node, _moment, _step_moment, _tabs overrides, finishes()), scripts/tree_motion.gd (timing consts + glow()), scripts/scroll_reveal.gd (crown_at/crown_k crown pop, new_at/new_k ribbon pop-in), tests/test_chapter_finish.gd, tests/show_chapter_finish.gd, CHANGELOG.md.
./gd check: all ok (the new test and show included). On one earlier run show_janitors went over budget (mean 4.33 ms) and passed on the reruns. It's untouched by this change.
Screenshots (shots/TF3-4/5/6.png): at 4 s the glow halos on the nodes, the faint ring and the line over the sky. At 5 s the grey ribbon with its crown. At 6 s the blue Your park ribbon has popped in under it and the switch starts.
Not verified: feel and timing in motion (only stills). Chapter 1 runs straight down from the hub, so its lower nodes (including the one just claimed) are below the visible sky and their glow happens off-screen. The map doesn't pan to them, and this ticket doesn't change that.
Guesses: timings; the text wording; the glow look (3 faint butter discs per node + one fading ring). When a chapter finishes without opening a new one (themes), the ribbon stays in colour and gets its crown, with no switch: greying it and then colouring it back would flicker. Dropping a theme and finishing it again plays the moment again. If the tree is closed mid-moment, it carries on at the next open.
Frame: mean 0.15 ms, worst 0.21 ms (show_chapter_finish)
Demo: ./gd demo res://tests/show_chapter_finish.gd (at 1 s the last node of A fresh start is claimed; at about 3.3 s the glow wave and the line come; at about 4.4 s the crown pops on the greying ribbon; at about 5 s Your park pops in and the tree switches; repeats every 10 s)

> **todo 2026-12-11T14:59:21:** Owner: feel ok but too cheap/boring, wants much more pizzazz. Rework the moment, keep what works (fires once per chapter on the finishing claim, never after a load; ribbon pop-in; the existing switch at the end; clicks ignored while it plays).
1. Pan out first: when the last node is claimed the view is on the hub and chapter 1's lower nodes (incl. the claimed one) are off-screen. Before the moment, glide/zoom the map so the whole chapter is visible; glide back for the switch.
2. Theme: FIREWORKS (owner's pick). Bursts over the sky in the chapter's colour(s) (Palette only), e.g. a first burst at the claimed node, then a few more over the chapter, sparks falling and fading; the nodes still light up from the hub out. 'Chapter finished: <title>' over the sky as now. More going on than the current faint glow.
3. The crown gets a journey (owner's idea): it appears in the hub (sparkle), circles around it / takes a playful path (comet-like with a sparkle trail), then flies to its place on the ribbon and clicks in with a pop + small spark puff.
4. Only after it clicks in, the ribbon loses its colour from one end to the other (a wipe, not a fade); then the next ribbon pops in and the tree switches.
Notes: total length may grow to ~4-5 s; keep timings in TreeMotion consts. Particles/sparks in their own small nodes (CLAUDE.md: don't redraw big nodes every frame); show_chapter_finish must stay under the frame budget. Update the test for the new beats and the show script/handoff timings; screenshots of a burst, the crown mid-flight, and the half-drained ribbon.

> **review 2026-12-11T15:21:27:** Reworked the chapter-finished moment for more pizzazz. These still work as before: it fires once, on the claim that finishes the chapter, and never after a load; the next ribbon pops in; the existing onion switch plays at the end; clicks are ignored while it plays.
New beats (s after the last claim's motion; all timings are TreeMotion consts, about 5.1 s in total):
- 0-0.6: the map glides and zooms out until the whole chapter shows under the text band. Chapter 1 is 832 map px tall, so it needs the 0.5 min zoom.
- 0.4: the warm wave runs out from the hub and each node glows as it passes. The ring and halos are stronger than before.
- 0.35-2.6: six fireworks. A rocket rises for 0.35 s, then 22 sparks burst out, slow down, fall and fade (they shrink as they go). The first bursts just above the claimed node, the rest over the chapter's nodes. Colours are the chapter ribbon's colour and accent plus BUTTER and CLOUD, all from Palette.
- 0.8: 'Chapter finished: <title>' fades in over the sky and holds about 2.6 s.
- 1.4: a crown sparkles up in the hub (a turning 4-point star), runs one lap round it and flies along a comet arc to the ribbon, trailing little stars. It is big while it flies and shrinks to ribbon size as it lands.
- 3.3: it clicks in: the crown pops on the ribbon and a ring of sparks puffs out.
- 3.5-4.1: the ribbon's colour drains from the roller end to the tail. It is a wipe with a bright seam, not a fade.
- 4.2: the next ribbon pops in.
- 4.8: the map glides back to where it was and the tree switches.
Files: scripts/tree_motion.gd (new timing consts; spark(), crown_path(), crown_scale(), fit_zoom()), scripts/tree_screen.gd (Fireworks node in sky px, Crown node in screen px, new _step_moment beats, _glide_map), scripts/scroll_reveal.gd (crown_spot(), crown_points() now shared, drain_at/drain_k wipe via _ribbon_body clipping), tests/test_chapter_finish.gd (new beats plus pure checks), tests/show_chapter_finish.gd (claim at 0.7 s), CHANGELOG.md.
./gd check: all ok.
Screenshots: shots/TF3-4.png shows the first burst over the claimed node, a rocket rising, glow halos, the wave ring and the line fading in, with the whole chapter on screen. shots/TF3-6.png shows the crown mid-flight with its star trail, bursts fading over the chapter and the line. shots/TF3-7.png shows the crowned ribbon half drained: grey on the left, then the seam, then red.
Not verified: feel and timing in motion (I only looked at stills). The frame line below comes from check's first 120 frames, which end before the fireworks start; the drawing is about 150 small primitives at most, in nodes of their own. I did not check a window size other than 1280x720.
Guesses: all timings; the spark physics; the burst places (claimed node first, then every 5th node); the crown's colour (the ribbon's accent); the lap radius of 70 px; the drain direction (roller end to tail); the text moved up to 10 % of the sky height so the chapter fits under it. When a chapter finishes without a next one (themes), there is no drain or switch, but the map still glides back.
Frame: mean 0.11 ms, worst 0.12 ms (show_chapter_finish)
Demo: ./gd demo res://tests/show_chapter_finish.gd (claim at 0.7 s; at 3.1 s the view pulls out and the fireworks start; at 4.5 s the crown appears in the hub, laps it and flies; at 6.4 s it clicks into the ribbon; the colour drains; at 7.3 s Your park pops in; at 7.9 s the view glides back and switches; repeats every 10 s)

> **todo 2026-12-11T15:32:27:** Owner: looks great, keep everything except the crown's path. After its lap the crown snaps: it changes direction (about a 180° turn) and stops dead. It should feel lively and smooth, following only tangents with no cut in f' or f''. Cause (TreeMotion.crown_path): the lap ends at the top heading right at ~400 px/s, but the flight is a quadratic Bezier whose first control point is up-left towards the ribbon, with a smoothstep starting at speed 0. Fix: (1) let the lap run past one turn (~1.25) and leave the circle where its tangent points towards the ribbon; (2) make the flight a quintic Hermite curve that matches the lap's position, velocity and centripetal acceleration where they join, landing with velocity easing to 0; keep LAND_AT and the other timings; (3) add a test that samples crown_path around the join and checks velocity and acceleration are continuous (finite differences). Update the demo timings in the handoff if they move.

> **review 2026-12-11T15:40:59:** Fixed the crown's snap after its lap. Everything else in the moment is unchanged. In TreeMotion.crown_path: (1) The lap now runs between 1 and 2 turns, worked out from where the ribbon is. The crown leaves the circle at the point where its tangent (clockwise) points straight at the ribbon. That is phi = angle(dest-hub) - acos(R/|dest-hub|), and the lap's angular speed is set so the lap still ends at CIRCLE_TIME. (2) The flight is a quintic Hermite curve. At the join it matches the lap's position, velocity (R*w along the tangent) and centripetal acceleration (R*w^2 towards the hub). It lands on the ribbon with velocity and acceleration both 0. LAND_AT and every other timing stay the same. FLY_ARC is removed. (3) tests/test_chapter_finish.gd: for 3 ribbon directions (up-left, up-right, down) it samples crown_path on both sides of the join with 2nd-order one-sided finite differences. Velocity on the two sides is within 2 %, acceleration within 5 %. It also checks that the crown leaves heading at the ribbon (dot > 0.999) and lands with speed < 5 px/s.
Files: scripts/tree_motion.gd, tests/test_chapter_finish.gd.
./gd check: all ok except show_janitors (mean 5.25 ms) in the parallel run. Run alone it gives mean 2.25 ms, worst 3.50 ms. This change doesn't touch it; it was also flaky on the earlier attempt.
Look: I rendered the demo as a movie and read the frames 5.3-6.5 s. In the demo the ribbon is lower-left of the hub. The crown laps clockwise, peels off on the left side along its tangent, and runs a smooth arc down to the ribbon with its star trail, easing in. There is no turn-back and no stop.
Not verified: feel at full frame rate (I only read stills every 4 frames). Lap speed is higher on long laps: up to about 2 turns in 1.1 s, about 650 px/s at R=70.
Guesses: clockwise lap; at least 1 full turn, so the sweep is 1-2 turns rather than exactly ~1.25.
Frame: mean 0.88 ms, worst 5.49 ms (show_chapter_finish)
Demo: ./gd demo res://tests/show_chapter_finish.gd (claim at 0.7 s; at 4.5 s the crown sparkles up in the hub and laps it; at about 5.6 s it peels off along its tangent towards the ribbon with no snap; at 6.4 s it clicks in; drain, Your park pops in at 7.3 s, switch at 7.9 s; repeats every 10 s)

> **todo 2026-12-11T15:51:20:** Owner approved the feel and look as is (2026-12-11). Only rebase t/TF3 onto master and resolve the scripts/tree_screen.gd conflict with TF7 (claim star), keeping both the claim star and the chapter-finished moment working. No other changes. ./gd check must pass; name the show_chapter_finish and show_tree frame lines in the handoff.

> **review 2026-12-11T16:03:10:** Rebased t/TF3 onto master (8ee044d, with TF7 and TF2 in it). The tree_screen.gd conflict with TF7: TF3's Glow class is kept and its old Glyph class is dropped, because master's ClaimStar replaces it. In _play, TF2's follow-view block and TF3's finishes()/_moment start now both run. The claim star flies to the hub, then the moment plays.
One small fix was needed to keep both working, so this is more than a conflict resolution. TF2's follow glide-back at CLAIM_END and the moment's own glide-out ran as two tweens on the map at once. Now: (1) the follow doesn't glide back when a moment is pending; (2) the moment records the pre-follow view (_home) as its home and clears _home; (3) the moment glides with _glide_view (the same map._tween) in place of its own _glide_map, which is removed. The timings and the end points of the glides are unchanged. tests/test_chapter_finish.gd now compares home as {pan, zoom}.
./gd check: all ok.
Screenshots of the demo (shots/TF3-r2/4/6/7/9.png): at 2 s the claim star flies into the hub; at 4 s the chapter is zoomed out with the ring, the glow and the first burst; at 6 s the crown is mid-flight with its trail, the bursts are falling and the line shows; at 7 s the crowned ribbon is half drained; at 9 s Your park has popped in and the tree has switched.
Not verified: feel in motion at full frame rate.
Frame: mean 0.19 ms, worst 0.32 ms (show_chapter_finish)
Frame: mean 1.06 ms, worst 1.73 ms (show_tree)
Demo: ./gd demo res://tests/show_chapter_finish.gd (claim at 0.7 s with TF7's claim star; at about 3.1 s the view pulls out and the fireworks start; at 4.5 s the crown laps the hub and flies; at 6.4 s it clicks in, then the drain; at 7.3 s Your park pops in; at 7.9 s it glides back and switches; repeats every 10 s)
