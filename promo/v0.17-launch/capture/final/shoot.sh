#!/usr/bin/env bash
# MODE=… shoot.sh <name>: $TAPES/<name>.jsonl from shots/<name>.json with the
# kit's record-live.py (waits on what the screen shows; soft waits), 120x32
# cells of 12x26 px, bzz in the take's env. A tape already there is kept as
# run/<name>.<time>.void.jsonl, never overwritten.
set -euo pipefail
. "$(dirname "$0")/env.sh"
name=$1
mkdir -p -m 700 "$TAPES" "$A/run"
install -m 600 "$A/shots/$name.json" "$A/run/$MODE-$name.timeline.json"
[[ -e $TAPES/$name.jsonl ]] && mv "$TAPES/$name.jsonl" "$A/run/$MODE-$name.$(date +%s).void.jsonl"
exec "$KIT/scripts/record-live.py" --out "$TAPES/$name.jsonl" --cols 120 --rows 32 \
  --cell-width 12 --cell-height 26 --timeline "$A/run/$MODE-$name.timeline.json" --start-after 3 --tail 2 -- "$A/bzz.sh" </dev/null
