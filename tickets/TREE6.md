---
id: TREE6
title: Redesign the park tree as a real skill tree (connected nodes, prerequisites, paths)
status: todo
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
