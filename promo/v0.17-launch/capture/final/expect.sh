#!/usr/bin/env bash
# MODE=rehearsal|real expect.sh: what the take's tapes must show (the kit's
# tape-expect.py). In MODE=real the model's own words are not fixed: the
# checks name what the line claims (the reply in the thread; the command
# asked, shown, allowed; its result in the thread), not the wording.
set -uo pipefail
. "$(dirname "$0")/env.sh"
X=$KIT/scripts/tape-expect.py; status=0
check() { local t=$TAPES/$1.jsonl; shift
  if "$X" "$t" "$@" > "$A/run/expect-last.txt" 2>&1; then echo "ok   $MODE $(basename "$t") $*"; else echo "FAIL $MODE $(basename "$t") $*"; tail -40 "$A/run/expect-last.txt"; status=1; fi; }
check mention send-0.1 +'@Scout what is 17 times 23?'
check mention answer:seen+0.2 +'@Scout what is 17 times 23?' +'↳ 1 reply' -error
check mention shown +'context · 1 reply' +'◆ Scout · managed by you' +'391' -error
check hands banner +'Scout asks to run a command in /mnt/site' +'Ctrl-Y to see and answer it'
check hands dialog +'a real command waits for your answer' +'./test.sh' +'that is the whole command' +'a allow'
check hands allowed+0.3 -'a real command waits for your answer'
check hands shown +'context · 1 reply' +'◆ Scout · managed by you' +'3 checks passed' -error
if [[ $MODE == rehearsal ]]; then
  check palette-b list +'Search actions, channels, people, apps, themes' +'PALETTE'
  check palette-b found +'# design' +'Search messages for «design»' -error
  check palette-b opened:seen+0.5 +'message #design' -'PALETTE' -error
fi
exit $status
