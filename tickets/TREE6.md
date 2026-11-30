---
id: TREE6
title: Redesign the park tree as a real skill tree (connected nodes, prerequisites, paths)
status: done
deps: 
area: design
parent: 0.8
human: true
owner: 
since: 
---
## Goal
Owner, 2026-11-29 (TREE2 review): "This isnt a tree but more like a list of things that unlock or need to be build to unlock
level. I imagined more like a real "skill tree" where you start at a node (let's say your first park) and it allows the player
to unlock "build paths" through selecting upgrades or skills or else. Let's say the first node would be to unlock the park then
the game starts, then during gameplay you want to unlock "building leveling (to lvl 2)" this would cost 2 or so points, which you
could get from doing missions or the level paths before unlocking more. And things like Pandas would need to unlock previous
things first as well as potentially other things like quests needs to be complete or pay money as well to a contractor and 3
skill points."
Rework `docs/design/game.md` → "The park tree" (Decided 2026-11-27): the root node, node prerequisites, costs (points, money,
quests), where points come from (missions, level paths), what happens to the 5-condition gate and the tiers, how themes fit in.
Then adjust TREE1 logic, TREE2 (screen), TREE3 (bar). The 0.8 tickets wait on this.

## Options (Claude draft, 2026-11-30)
What every option shares, from your words:
- **A node** = one thing you unlock: a building or animal, a capability (building level 2, a 2nd shed, a plot), or a
  system (guards, Visit). It shows its prerequisites as lines to earlier nodes.
- **A node's cost** = tree points, plus optionally money ("pay the contractor") and/or a quest that must be done first.
  Example: *Panda Habitat* needs Wall Habitat + Bamboo Grove, the quest "a habitat at comfort 80", $2,000, 3 points.
- **Points** come from park levels (1 per level, as today) **and missions**: short goals on the goal card after
  onboarding ("Serve 200 guests in a day", "Catch 3 bad actors"), each worth 1 point. The 5 gate conditions become
  missions too.
- **Root:** "Open your park", already owned. Onboarding goal 6 becomes "Open the park tree, buy your first node".

### A. One tree for everything
```
                       ┌─ Building lv 2 ─ Building lv 3 ─ ...
                       ├─ 2nd shed ─ Specialties ─ 3rd shed
 Open your park ───────┼─ Plot 1 ─ Plot 2 ─ ...
                       ├─ Guards ─ Accuse ─ Visit & send ─ ...
                       └─ Choose a theme ─┬─ Zoo:  Habitat ─ Glass ─ Aviary ─ Panda ...
                                          └─ Fest: Arch ─ Stalls ─ Stage ...
```
Park level stops unlocking things and only gives points. Sheds, plots, building level, fences and animals all move into
the tree. Systems (guards, Visit) can be nodes, so a player chooses what to unlock first.
- Good: this is a skill tree in the fullest sense. Parks differ a lot, and the tree is where the whole game shows its progress.
- Cost: the biggest rework. ParkLevel.UNLOCKS goes away, onboarding's "systems arrive over time" turns into nodes,
  and the risk of a soft-lock grows (say a player who never buys Guards). TREE1 gets rewritten.

### B. Park trunk + theme branches (recommended)
```
 Open your park ─ Building lv 2 ─ 2nd shed ─ Building lv 3 ─ Specialties ...     (trunk: park skills, neutral)
        │
        └─ Choose a theme  (needs the 5 missions = today's gate)
               ├─ Zoo ─ Habitat ─┬─ Glass ─ Otters
               │                 ├─ Wall ── Takin ─┐
               │                 │  Bamboo Grove ──┴─ Panda ($2,000 + quest + 3)
               │                 └─ Aviary
               └─ (2nd theme: opens once the 1st has N nodes)
```
The trunk holds the neutral park skills you named (building leveling and the like). Each theme is its own branch of
connected nodes. Prerequisites replace tiers and their checklists, and the old tier checks become quests on single nodes.
Park level keeps the pace (it gives points and caps how deep you can go); guards, Visit and onboarding stay as they are.
- Good: you get real paths and prerequisites, panda-style nodes, and the screen reads as a tree. It keeps the
  2-theme rule and frozen buildings. TREE1's data mostly gets reshaped (tiers become prerequisite lists), not thrown away.
- Cost: points and missions are new work, and so is a small trunk of 5–8 nodes.

### C. Today's tree, drawn and wired as a tree
The current tiers stay, but inside each tier the nodes are chained by prerequisites and drawn as connected nodes. The
root is added and the gate card becomes the root's quest. Points stay at park level only.
- Good: the smallest change; TREE2 is the only real rework.
- Cost: it still has no trunk, no money or quest costs and no missions, so most of what you asked for is missing. Picking it means it may still read
  like a list.

### Open in every option
1. Does a node unlock instantly, or does a builder have to build it (a timer, like upgrades)? Default: instant.
2. Dropping a theme: do you get the points back? Default: yes, half.
3. Total points vs nodes: about enough for half of a theme's branch plus the trunk (as decided on 2026-11-27)?

## Owner's design (2026-11-30) → written into docs/design/game.md → "The park tree". Options A–C above are superseded.
Claude's review passes ("does this make sense / why not / is it possible"), and what each one changed:
1. Missions give ✦ and dropping refunds ✦ → you could farm by picking and dropping a theme. → Rewards are paid once per park, ever.
2. If guards or Visit cost ✦, a player who never buys them is defenceless while bad actors arrive from day 3. → Order and
   Neighbours are mission-only branches, and defence is never bought. A test checks the no-soft-lock invariant.
3. 25 ✦ never buys a whole chapter, so "finished + crown" would never happen. → Default: crowned when any one branch's far
   end is claimed. OWNER: confirm.
4. Background constellations look like tree lines. → Thinner, fainter, cooler, and kept clear of nodes.
5. A theme node that needs a Your-park node (specialties) can't be drawn across chapters. → It shows as one more requirement dot.
6. Is the neutral park too long before a theme? → "Choose a theme" keeps exactly the 2026-11-27 gate (owner-decided); after
   it, Your park and the theme run in parallel.
7. Claiming from a pin skips the fuse moment. → Claims queue their fuse animations for the next tree open.
8. Dragging forever, you get lost. → Clamped bounds, plus Home or a double click to recentre.
9. The chapter tabs and the half-half card fight for the side. → The tabs are ribbons on the left roller, and the card covers them while open.
10. "Locked further away doesn't show connections": nodes stay as faint icons, so planning still works. Only the lines are
    hidden, like stars not yet joined into a constellation.
11. "Nothing" rewards → every node gives something.
12. "Last opened" read as the last chapter that opened (not the last one viewed). OWNER: confirm.
13. Possible in Godot? Yes. It's all _draw and polygons plus the existing Motion, Effect, InsetPanel.place and the park
    camera's pinch/pan rules. No assets, no addons.
Tickets: TREE7 model, TREE8 layout, TREE9 star map, TREE10 node look, TREE12 scroll (all parallel); TREE11 motion
(after 8+10); TREE2 screen (after 7, 9–12); TREE13 pins + hero (after 2); TREE3 bar (after 2).
