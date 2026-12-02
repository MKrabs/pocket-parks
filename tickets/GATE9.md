---
id: GATE9
title: Owner plays chapter 1 like a stranger and picks a first theme
status: done
deps: NEW1, NEW2, NEW4, NEW5
area: decision
parent: ch1
human: true
owner: 
since: 2026-12-03T00:23:49
---
## Goal
Close the `ch1` bundle. Done when: a new player finishes chapter 1 and picks a first theme without help, and can't get
stuck (money may go negative, but you can recover). Play a fresh park up to the theme picker. Then `./tix done GATE9` and `./tix close`.
New notes go to the Inbox in tickets/BUNDLES.md.

## Checklist
Fresh park: `mv ~/.local/share/godot/app_userdata/"Pocket Parks"/park.json{,.bak}; ./gd run`

**Missions count (NEW1, NEW2)**
- [ ] "Plant a tree beside a path" and "Build a snack cart" wait until you build one (the start map's trees don't count)
- [ ] Hire a guard → the mission is claimable
- [ ] Visit a bot park and send 5 guests → both missions are claimable
- [ ] Fines and a busy day tick their missions (strolls, guests in a day)

**Money (no ticket: going negative is allowed)**
- [ ] Spend nearly everything and let a day end with staff: money may go negative, and you can still climb back out

**The tree explains itself (NEW4)**
- [ ] A locked node's card says what it waits for
- [ ] ✦ needs show a ✦ and "1 of 2 ✦"-style progress
- [ ] The mood mission shows your best day so far
- [ ] After chapter 1, "Choose a theme" is pinned

**Build bar (NEW5)**
- [ ] During chapter 1 only its builds are offered; the rest appears after it
- [ ] The bar is open at "Connect the gate to the path"
- [ ] The Fountain says it needs a Water builder; a tree-locked item opens the tree on its node

**Overall**
- [ ] From a fresh start you reach the theme picker without getting stuck (no ✦ dead end)

**Not this bundle:** mid-game money and upgrading everything (economy), staff homes and counts (Park life),
tree feel (next bundle).
