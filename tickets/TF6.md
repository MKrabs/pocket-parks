---
id: TF6
title: Show scripts the owner can watch: no name dialog, about 10 s before each change
status: doing
deps: 
area: tools
parent: tree
human: false
owner: worker-TF6
since: 2026-12-03T00:34:24
---
## Goal
(Owner, NEW2 review) Show scripts run too fast to watch, and the park name dialog covers them.
1. Show scripts start with the name dialog skipped (the park already named).
2. Each step the owner should watch holds for about 10 s before the change happens (a shared const that a show
   script can read, not a number per script). Update the existing show_*.gd that step through changes, and keep
   their `Demo:` timings in the handoffs current only for this bundle's tickets.

## Acceptance
- `./gd check` still passes, including the frame budget (shows get longer; check the check run time and name it).
- Name every show script you changed.

## Guesses allowed
How the dialog is skipped; which scripts count as "stepping through changes".
