---
id: GATE7
title: Owner plays 0.7 + 0.8 end to end (first start, chapter 1, the park tree)
status: done
deps:
area: decision
parent: 0.8
human: true
---
## What happened
The owner played a fresh park in the real game (not demos). This is the first full play since GATE6, 35 tickets ago.
The notes below are sorted. Nothing here becomes a ticket until the owner picks the next feature;
then the matching pile is written as that feature's tickets, ending in GATE8.

## Fixed during the gate (uncommitted, ./gd check ok)
- Game didn't start on master: stale class cache after merges (TreeScreen, PinBar). `./gd run` now imports first.
- Crash: "Open in tree" on a pin card (the card freed the button it was handling). Same for "Drop theme".
  Fixed in TreeScreen._fill_card (queue_free).
- Pin bar rebuilt its rows with free() every second when progress changed: same crash risk, and a likely cause of
  some lost clicks. Fixed the same way.
- Log spam: level ring drew a 1-point line at tiny XP progress (hud._draw_badge).

## Bugs (no product decision needed)
1. Buttons sometimes don't click (claim, open gate, ...). Pin bar rebuild fixed above; card buttons not yet reproduced.
2. Caretaker still says the gate "has seen better days" after it's repaired.
3. A pin card can be opened again while open; the pop animation replays.
4. Missions complete from things already in the park: "tree by the path" done with nothing done, a second gate
   counts, snack cart counts the existing stand. (Decide: count only what's built after the quest appears?)
5. "Visit a park" can't be finished playing alone (likely: no other park on the network).
6. Clicks go through open UI: plots/buildings clickable under a card; the park-name popup can't be closed by
   clicking outside. Wants one shared rule: click outside closes.
7. First-catch cutscene plays while the tree scroll is open. Should wait until it closes.
8. Tree hub ✦: lines draw over the centre circle; start them under it.
9. Ribbons vanish when a card opens. Keep them or animate them out.
10. Builder shed lists Carpenter and Carpenter Lv 2 as two rows. Merge them.
11. Janitors bunch up and walk together; 10 janitors don't keep the park clean.
12. Money goes below 0 (−20 € on a new day) after building early. Soft-lock risk.

## Clarity: a new player gets lost (biggest finding)
- Dead end: no ✦ left, never reached a second theme. ✦ only come from level-ups and missions, and nothing warned
  that spending them on park skills delays the theme.
- Locked nodes don't say why. Nodes don't show progress toward a need ("1 of 2 ✦").
- The tree card should show a ✦ next to ✦ needs.
- "Connect the path": the shop is hidden. Idea: the shop pinned by default.
- Everything is buildable from the start: you can spend into the ground before the park opens. Idea: only the
  ch. 1 builds are enabled at first.
- Fountain didn't build: needed a water specialist (second builder). Nothing says so.
- Wanting a locked building (park cafe) gives no path to it. Idea: long-press a locked item → tree opens on its node.
- "Happy day" mission: no idea where the 70 happiness came from.
- Guest-covered paths can't be hovered; nothing tells you about C (charm view).
- Janitors and guards: players ask who the blobs are; no count shown. Idea: a building of their own, like builders.
- Too much money mid-game: upgrading everything.

## Tree feel
- Keep: the claim fuse animation ("soo nice, I love it"). The hero ride (TREE13).
- Claim should also show something like a star. Owner wants to talk about this first.
- Camera should zoom out to follow claim effects that land off screen (like NSMB Wii's map unlock).
- Finishing a chapter (fresh start) needs a moment: animation, ribbon change, or a cutscene.
- No obvious way to close the scroll.
- Card: opens too "pow", closes instantly, feels imposing and empty. Unpin needs an animation.
- Ribbons: active one barely stands out. Idea: dock-style, grows on hover/active.
- Node titles less technical, more whimsy (TREE21).

## Park life (later)
- Upgrades don't change how buildings look.
- Apart from guests the park is static; builder animation is boring (the fenced-off construction is nice).
- The next-day popup is annoying; you can't tell when a day ends. Idea: sun/moon cycle.
- Robbing the snack cart: does it matter to the player?
- Should buildings be movable?
- Shop: picking building types is fiddly; a carousel won't scale.
