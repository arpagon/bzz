#!/usr/bin/env bash
# bzz-as.sh <you|sam> [args…]: the published 0.17.0 binary as that generated
# person of the six-shot fixture: You is promo_fixture's viewer ($W/fixture),
# Sam a profile film_people wrote from the same state.json ($R/sam). Each has
# a home of its own, no session bus, true colour, and as PULSE_SERVER the
# sound server in a container that sound.sh started for them ($R/pulse-<who>),
# else a socket that does not exist. Passphrase on descriptor 3.
. "$(dirname "$0")/env.sh"
who=$1; shift
case $who in you) P=$W/fixture;; sam) P=$R/sam;; *) echo "who?" >&2; exit 2;; esac
Hm=$R/home-$who; mkdir -p -m 700 "$Hm"
# A random PulseAudio cookie (see kit/isolate.sh: without one, PipeWire refuses bzz 0.17.0's handshake).
[[ -s $Hm/c/pulse/cookie ]] || { mkdir -p -m 700 "$Hm/c/pulse"; head -c 256 /dev/urandom > "$Hm/c/pulse/cookie"; chmod 600 "$Hm/c/pulse/cookie"; }
pulse=$NOSOUND; [[ -s $R/pulse-$who ]] && pulse=$(cat "$R/pulse-$who")
cd "$Hm"
exec env -u DBUS_SESSION_BUS_ADDRESS -u SSH_AUTH_SOCK -u DISPLAY -u WAYLAND_DISPLAY \
  HOME="$Hm" XDG_CONFIG_HOME="$Hm/c" XDG_DATA_HOME="$Hm/d" XDG_STATE_HOME="$Hm/s" XDG_CACHE_HOME="$Hm/k" XDG_RUNTIME_DIR="$Hm" \
  BZZ_CONFIG_DIR="$P/config" BZZ_DATA_DIR="$P/data" BZZ_CACHE_DIR="$P/cache" BZZ_PASSPHRASE_FD=3 \
  COLORTERM=truecolor PULSE_SERVER="$pulse" "$B" "$@" 3<"$P/passphrase"
