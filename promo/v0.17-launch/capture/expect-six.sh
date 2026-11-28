#!/usr/bin/env bash
# What each model-free tape must show (the kit's tape-expect.py), with v0.17's
# screens: the status line ` NORMAL  #team  ● online`, keys at the frames'
# foot, the huddle's lanes. The kit's own list (kit/shoot-all.sh of the
# skill) is the v0.14-v0.16 one; the differences are listed in README.md.
set -uo pipefail
. "$(dirname "$0")/env.sh"
X=$KIT/scripts/tape-expect.py; T=$W/tapes; status=0
check() { local t=$1; shift
  if "$X" "$t" "$@" > "$W/run/expect-last.txt" 2>&1; then echo "ok   ${t#$W/} $*"; else echo "FAIL ${t#$W/} $*"; tail -40 "$W/run/expect-last.txt"; status=1; fi; }
check $T/overview.jsonl ready+0.2 +'● online' +'#team' +'NORMAL' -error
check $T/overview.jsonl end +'Launch post is scheduled for 9am.' +'Status page is ready too.' -error
check $T/keyboard.jsonl thread+2 +'context · 2 replies' +'🎉 1' -error
check $T/offline.jsonl cut-0.3 +'● online' -'● offline'
check $T/offline.jsonl open-0.2 +'offline · local results' +'Load test passed.' +'● offline'
check $T/media.jsonl media +'launch-card.png' +'Looks great' -error
check $T/media.jsonl themes+1.5 +'themes'
check $T/palette.jsonl list +'Search actions, channels, people, apps, themes' +'60 themes' +'PALETTE'
check $T/palette.jsonl found +'# design' -error
check $T/palette.jsonl opened +'message #design' -error
check $T/palette.jsonl hud-shown +'Start huddle  :huddle start' +'Huddle panel  :huddle'
check $T/palette.jsonl theme-shown +'Change theme…' +'Space o' +'Dracula'
check $T/huddle.jsonl end +'in the call' +'Ada' +'LIVE (others hear you)' -restricted -'needs PipeWire' -error
check $T/identity.jsonl end +'Keychain' +'work'
H2=$T/huddle2/you.jsonl
check $H2 check +'join the huddle?' +'your microphone works' -'needs PipeWire'
check $H2 lanes +'2 in the call' +'Sam' +'joined the huddle' -'needs PipeWire' -error
check $H2 live +'LIVE (others hear you)' +'2 in the call' -'needs PipeWire' -error
check $T/huddle2/sam.jsonl live +'2 in the call' -'needs PipeWire' -error
exit $status
