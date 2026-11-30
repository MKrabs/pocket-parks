---
id: TEST1
title: Fix tests/test_palette.gd: fails on master with "Invalid assignment of property or key 'text' ... on Nil" (./gd check red)
status: done
deps: 
area: tests
parent: 0.8
human: false
owner: worker-TEST1
since: 2026-11-30T13:22:17
---
## Goal
Found in TREE16 review, 2026-11-30: `./gd check` fails on master in tests/test_palette.gd (script error, a 'text' assignment on a Nil). Find the cause and make it pass again.

> **review 2026-11-30T13:15:29:** Cause: the FrameMeter autoload (scripts/frame_meter.gd) calls queue_free() in _ready when idle (no --fps/--budget, i.e. every test run). queue_free is deferred, so _process could still run once with _label unset and hit '_label.text = ...' on Nil. It depends on timing: 6 solo runs of test_palette passed, but it failed inside ./gd check. test_palette's own code was never at fault. Fix: set_process(false) before queue_free (one line, in the autoload, so every test and show script is covered). Files: scripts/frame_meter.gd. ./gd check: all ok, run twice in a row (zero non-ok lines). Not verified: a race can't be proven gone by passing runs; the reasoning is that _process can no longer be called once it is disabled. No visual change, no changelog line (no effect on players). Demo: logic only (worked example: ./gd check -> ok tests/test_palette.gd, where before it gave FAIL with SCRIPT ERROR Invalid assignment of property 'text' on Nil)
