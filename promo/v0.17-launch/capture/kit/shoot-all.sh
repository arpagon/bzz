#!/usr/bin/env bash
# Fresh fixture, then every shot in film order. film-v017: the six
# model-free shots of the launch film plus the palette; the huddle with a
# sound server in a container (BZZ_CAPTURE_PULSE_SERVER, required); the
# on-screen expectations are in ../expect-six.sh (v0.17's screens).
set -euo pipefail
# Paths: S = this capture kit, REPO = the bzz checkout, W = the work dir
# (an ignored experiment folder holding buzz-pin/, bin/, fixture/, tapes/).
S=$(cd "$(dirname "$0")" && pwd); REPO=${REPO_SRC:?the git archive of the release tag}; W=${PROMO_WORK:-$PWD}
C=$W; cd "$C"
SK=${KITS:?the skill scripts folder}
[ "${SKIP_SETUP:-0}" = 1 ] || "$S/setup-fixture.sh"
"$S/shoot.sh" overview live 8
"$S/shoot.sh" keyboard
(sleep 7.7; tmux kill-session -t dawn-relay) & "$S/shoot.sh" offline; wait; "$S/restart-relay.sh"
"$S/shoot.sh" media
"$S/shoot.sh" palette
: "${HUDDLE_PULSE_SERVER:?a sound server in a container for the huddle (never the sound of this machine)}"
BZZ_CAPTURE_PULSE_SERVER=$HUDDLE_PULSE_SERVER "$S/shoot.sh" huddle huddle 0 26
CMD="$S/identity-shell.sh" COLS=130 ROWS=14 START=1.5 "$S/shoot.sh" identity
