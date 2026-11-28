#!/usr/bin/env bash
# The shell of the `demo` shot: a fresh, empty home under $R/demo (no bzz
# configuration at all, as on a machine that never ran bzz), `bzz` on PATH as
# the published 0.17.0 binary, no session bus, no sound server, true colour.
# The recorder runs this; the timeline types `bzz demo` at its prompt.
. "$(dirname "$0")/env.sh"
D=$R/demo
rm -rf "$D"; mkdir -p -m 700 "$R" "$D" "$D/home" "$D/bin" "$D/tmp"
ln -s "$B" "$D/bin/bzz"
cd "$D/home"
exec env -i HOME="$D/home" XDG_CONFIG_HOME="$D/home/.config" XDG_DATA_HOME="$D/home/.local/share" \
  XDG_STATE_HOME="$D/home/.local/state" XDG_CACHE_HOME="$D/home/.cache" XDG_RUNTIME_DIR="$D/tmp" TMPDIR="$D/tmp" \
  PATH="$D/bin:/usr/bin:/bin" TERM="${TERM:-xterm-256color}" COLORTERM=truecolor LANG=C.UTF-8 \
  PULSE_SERVER="unix:$D/tmp/no-sound-server" \
  bash --norc --noprofile -c 'PS1="\[\e[38;2;255;176;0m\]\$\[\e[0m\] " exec bash --norc --noprofile -i'
