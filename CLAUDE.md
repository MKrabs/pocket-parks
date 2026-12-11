# project-szm: Pocket Parks

Isometric park builder in Godot 4.6 (GDScript). You build and run a park; themes (zoo,
festival, ...) are data packs. Conflict is implicit: you visit parks and send in guests and hidden bad actors. **The game definition
lives in `docs/design/game.md`. Read it before any gameplay ticket.** Current phase:
0.7 (first start) and 0.8 (the park tree); 0.3–0.6 released as 0.5.0. See the Roadmap in the design doc. Everything that doc marks
Parked stays parked.

## Roles
- **Owner (human):** decides direction, judges look and feel, approves merges.
- **Claude (main session):** orchestrator. Turns goals into tickets, runs the factory,
  reviews what comes back (it reads the diff, runs `./gd check` and looks at `./gd shot`),
  and keeps this file current. It doesn't silently assume: it picks a sensible default
  and writes the open question into the ticket.
- **Workers** (`.claude/agents/worker.md`): one ticket each, in their own worktree. They
  hand back with evidence. They never make product decisions.

## How work flows
- **Bundles** (`tickets/BUNDLES.md`: Now / Next / Later / Inbox / Shipped). One bundle at a time: a goal the owner can
  play, a "done when" line, 3–6 tickets (`parent: <bundle key>`) and a human GATE ticket that depends on all of them.
  The factory only claims tickets of the Now bundle. A GATE ticket carries a `## Checklist`: one `- [ ]` line per thing
  the owner should see while playing, grouped by the ticket it checks, plus what is known-broken and out of scope. Owner ideas and spec changes that come up mid-bundle go to the
  Inbox, not into tickets (small fixes on a ticket in review are still rejects). When the gate is played:
  `./tix close` ships the bundle (open tickets → Inbox, first Next → Now); then Claude sorts the Inbox into bundles,
  writes the next bundle's tickets and shows the owner the plan. Ticket the Next bundle only when it becomes Now.
- `tickets/<ID>.md` = one ticket. Header: status, deps, area, parent, human.
- `./factory` claims every READY ticket (todo + deps done + not human), up to the WIP
  limit of 4. It runs one `worker` per ticket in `.claude/worktrees/<ID>` on branch
  `t/<ID>`, headless, capped per run (`FACTORY_BUDGET_USD`, default $3).
- `./wall` = tmux view: board on the left, live worker panes on the right. Its status bar shows
  "▶ <bundle> ▓▓░░ 2/5   ◉ reviews open: N  [next] [all] [topic X·k]", always on (topic = related tickets: same id prefix, deps, or same source ticket).
- `./review` (or `/review`, or click a button in the bar) = the owner's review session: a `review` window goes through every
  review/blocked ticket one by one. A `reviewer` agent (`.claude/agents/reviewer.md`) summarises, opens the demo
  (`./gd demo res://tests/show_<x>.gd`, named on the handoff's `Demo:` line) or draws the logic, asks 1–3
  questions, then approves/rejects/unblocks on the owner's word, and the next ticket comes up.
- `./review gate` (or the bar's `[play GATE…]` button, shown once every ticket of the Now bundle is done) = the gate
  window: the checklist ticks live on the left, and on the right the `reviewer` in gate mode walks the owner through it
  (demos from master, the files several tickets changed, notes → Inbox or a fix ticket), then tidies the CHANGELOG,
  commits and runs `./tix close`. `./tix gate` prints the gate that is ready, `./review overlaps GATE` the shared files.
- `./tix board` (Now bundle + its tickets, then what's ahead), `./tix close`, `./tix approve ID` (merges the branch), `./tix reject ID "why"`,
  `./tix unblock ID "answer"`, `./tix done ID` (for human-only tickets).
- Logs: `tickets/log.txt` (state changes, cost per run), `logs/<ID>-<time>.jsonl`.

## Running and checking
```bash
./gd check          # headless: every tests/test_*.gd must pass, every tests/show_*.gd must stay under the frame
                    # budget (mean 4 ms CPU per frame, FRAME_BUDGET_MS; worst frame 16 ms, FRAME_WORST_MS).
                    # Run it before every commit.
./gd demo res://tests/show_x.gd  # a show script in a window, fps + worst frame readout at the top
./gd shot out.png   # offscreen render of the main scene (xvfb), then look at the PNG
./gd run            # play it in a window (humans)
./gd edit           # Godot editor (humans)
./gd export         # builds/PocketParks-macos.zip (universal, ad-hoc signed) + builds/PocketParks.x86_64
python3 test_tix.py # self-check for the ticket queue
```
Godot binary: `$GODOT`, default `~/Downloads/Godot_v4.6.2-stable_linux.x86_64`.

## Rules
- **Verify before you claim.** "Done" means `./gd check` passes and you looked at a
  `./gd shot` for anything visual. Report the commands you ran and what came back. Also
  name what you could *not* verify (e.g. mouse feel can't be screenshotted).
- **Smallest change that meets the acceptance criteria.** No abstraction with one
  implementation, no scaffolding for later tickets, no addons or dependencies.
- **Product decisions belong to the owner.** Implementation details are yours: guess,
  and name the guess in the handoff.
- **Parked means don't design it or scaffold for it.** See `docs/design/game.md` → Parked.
- New ideas become one line in the Inbox of `tickets/BUNDLES.md` right away, so nothing lives only in chat.
- **Slowdowns** (a show script near or over the frame budget, fps dropping) get one line in `tickets/PERF3.md` → Slowdowns, the list for the periodic performance review.
- **Changelog:** every ticket that changes what a player sees or does adds a line under `## [Unreleased]` in
  `CHANGELOG.md` (Added / Changed / Fixed, player words, no ticket IDs). Claude turns Unreleased into a version.

## Godot conventions
- GDScript, typed (`var x: int`). Tabs for indentation.
- `main.tscn` is the only scene file. Build node trees in code (`add_child(...)` in
  `main.gd` or in the scripts it creates). Text-merging `.tscn` files across worktrees
  goes badly.
- Scripts live in `scripts/`, one concept per file, with `class_name` when another
  file uses it. Keep pure logic (grid math, rules, the simulation) free of nodes so tests can reach it.
- Tests: `tests/test_<thing>.gd`, extending `SceneTree`. Copy the `ok()`/`done()` pattern
  from `tests/test_palette.gd`. Every non-trivial piece of logic gets at least one check.
- Draw with `_draw()` and polygons (no image assets in this phase). The one font is Nunito (`assets/fonts/`, OFL): use `Palette.FONT` / `Palette.FONT_BOLD`, never `ThemeDB.fallback_font`.
- Draw still things once. Never `queue_redraw()` every frame on a node that draws more than a few dozen primitives;
  split the moving parts into their own small node.

## Look
- **Colours:** natural, slightly pastel, only from `scripts/palette.gd` (no Color
  literals elsewhere). Extruded shapes: top face = base colour, sides use
  `Palette.shade(c, 0.12 / 0.22)`.
- **Forms:** semi-rounded squircles (superellipse, n ≈ 4) for solid objects, never sharp boxes. Where the real thing
  has another shape (dome, continuous wall, glass, water in a basin, nets, rails), draw that as **one clear silhouette**,
  not many small blocks. See `docs/design/game.md` → Shape language. Soft, low-contrast outlines if any.
- Isometric 2:1 tiles. Background `Palette.CREAM`.
