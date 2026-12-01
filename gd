#!/usr/bin/env bash
# gd: the one way agents and humans drive Godot here.
#   ./gd check              import + run every tests/test_*.gd headless, then time every tests/show_*.gd
#                           (fails if the mean frame is over FRAME_BUDGET_MS, default 4, or the worst over
#                           FRAME_WORST_MS, default 16); non-zero on any failure
#   ./gd frame script       "mean worst" CPU ms per frame of a show script, 120 headless frames
#   ./gd shot [out] [sec] [script]
#                           render offscreen (xvfb), save the frame after `sec` seconds (default 1)
#                           to out (default shots/main.png). Renders the main scene, or with `script`
#                           a SceneTree script (e.g. res://tests/show_buildings.gd) that builds its own view
#   ./gd export             build builds/PocketParks-macos.zip (universal, ad-hoc signed) and builds/PocketParks.x86_64
#   ./gd demo script        open a SceneTree script (e.g. res://tests/show_first_catch.gd) in a real window with an fps readout,
#                           for review demos; like shot, it never touches the real save
#   ./gd run                open the game in a window (humans)
#   ./gd edit               open the editor (humans)
set -uo pipefail
cd "$(dirname "$0")"
G="${GODOT:-$HOME/Downloads/Godot_v4.6.2-stable_linux.x86_64}"
[ -x "$G" ] || { echo "gd: Godot not found at $G (set GODOT=...)" >&2; exit 3; }
BUDGET="${FRAME_BUDGET_MS:-4}"  # mean CPU ms per frame a show script may take headless (./gd check)
WORST="${FRAME_WORST_MS:-16}"   # its longest single frame (one 60 fps frame)
fail_on_errors() { ! grep -E 'SCRIPT ERROR|Parse Error|Failed to load script|FAIL' ; }

case "${1:-}" in
  check)
    timeout 120 "$G" --headless --path . --import >/dev/null 2>&1
    rc=0
    # Tests, 8 at a time; a failing one gets a second, solo run before it fails (parallel runs can hear each
    # other's LAN discovery, e.g. test_picker counting a "friend").
    while read -r st t; do
      if [ "$st" != ok ]; then
        out="$(timeout 60 "$G" --headless --path . -s "res://$t" 2>&1)"; trc=$?
        if [ $trc -ne 0 ] || ! fail_on_errors <<<"$out" >/dev/null; then
          echo "FAIL $t (rc=$trc)"; grep -E 'ERROR|FAIL|Error' <<<"$out" | head -20; rc=1; continue
        fi
      fi
      echo "ok   $t"
    done < <(ls tests/test_*.gd | G="$G" xargs -P 8 -I{} sh -c \
      'out="$(timeout 60 "$G" --headless --path . -s "res://$1" 2>&1)" && ! printf %s "$out" | grep -qE "SCRIPT ERROR|Parse Error|Failed to load script|FAIL" && echo "ok $1" || echo "retry $1"' _ {} | sort -k2)
    # Draw budget: every show script, 120 headless frames each (4 at a time); an over-budget one (mean or worst)
    # gets a second, solo run before it fails, so a busy machine alone doesn't fail the check.
    while read -r s mean worst; do
      over() { awk -v m="$1" -v w="$2" -v b="$BUDGET" -v x="$WORST" 'BEGIN { exit !(m == "" || w == "" || m > b || w > x) }'; }
      if over "$mean" "$worst"; then read -r mean worst < <("$0" frame "res://$s"); fi
      if over "$mean" "$worst"; then
        echo "FAIL $s frame mean ${mean:-none} ms, worst ${worst:-none} ms (budget: mean ${BUDGET}, worst ${WORST})"; rc=1
      else echo "ok   $s frame mean $mean ms, worst $worst ms"; fi
    done < <(ls tests/show_*.gd | xargs -P 4 -I{} sh -c 'echo "{} $("$0" frame res://{})"' "$0" | sort)
    exit $rc ;;
  frame)
    timeout 60 "$G" --headless --path . -s "${2:?usage: ./gd frame res://tests/show_<thing>.gd}" -- --budget 2>&1 \
      | sed -n 's/^FRAME mean \([0-9.]*\) worst \([0-9.]*\)$/\1 \2/p' ;;
  shot)
    out="${2:-shots/main.png}"; frames=$(( ${3:-1} * 30 ))
    tmp="$(mktemp -d)"; mkdir -p "$(dirname "$out")"
    scene=(); [ -n "${4:-}" ] && scene=(-s "$4")
    timeout 120 "$G" --headless --path . --import >/dev/null 2>&1
    timeout 120 xvfb-run -a -s "-screen 0 1600x900x24" "$G" --path . --rendering-driver opengl3 "${scene[@]}" \
      --resolution 1280x720 --fixed-fps 30 --write-movie "$tmp/f.png" --quit-after "$frames" \
      >"$tmp/log" 2>&1
    last="$(ls "$tmp"/f*.png 2>/dev/null | tail -1)"
    if [ -z "$last" ] || ! fail_on_errors <"$tmp/log" >/dev/null; then
      echo "gd shot failed:"; grep -E 'ERROR|Error' "$tmp/log" | head -20; rm -rf "$tmp"; exit 1
    fi
    mv "$last" "$out"; rm -rf "$tmp"; echo "$out" ;;
  export)
    mkdir -p builds; rc=0
    for p in "macOS:builds/PocketParks-macos.zip" "Linux:builds/PocketParks.x86_64"; do
      out="$(timeout 300 "$G" --headless --path . --export-release "${p%%:*}" "${p#*:}" 2>&1)"
      if grep -q 'ERROR' <<<"$out" || [ ! -s "${p#*:}" ]; then echo "FAIL ${p%%:*}"; grep -A1 ERROR <<<"$out" | head; rc=1; else echo "ok   ${p#*:}"; fi
    done
    exit $rc ;;
  demo)
    timeout 120 "$G" --headless --path . --import >/dev/null 2>&1
    exec "$G" --path . -s "${2:?usage: ./gd demo res://tests/show_<thing>.gd}" -- --fps ;;
  run)  timeout 120 "$G" --headless --path . --import >/dev/null 2>&1; exec "$G" --path . ;;  # import: merges add class_names the cache lacks
  edit) exec "$G" --path . -e ;;
  *) sed -n '2,14p' "$0"; exit 1 ;;
esac
