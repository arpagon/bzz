# source: a scratch home for every bzz (and fixture driver) the kit starts:
# HOME and XDG_* in the work folder, no session bus, and PULSE_SERVER at a
# sound server in a container (BZZ_CAPTURE_PULSE_SERVER) or at a socket that
# does not exist (bzz 0.17 speaks to the session's sound server on Linux).
I=${PROMO_WORK:-$PWD}/home
mkdir -p -m 700 "$I" "$I/config" "$I/data" "$I/state" "$I/cache" "$I/runtime"
export HOME=$I XDG_CONFIG_HOME=$I/config XDG_DATA_HOME=$I/data XDG_STATE_HOME=$I/state \
  XDG_CACHE_HOME=$I/cache XDG_RUNTIME_DIR=$I/runtime
unset DBUS_SESSION_BUS_ADDRESS SSH_AUTH_SOCK DISPLAY WAYLAND_DISPLAY
export PULSE_SERVER=${BZZ_CAPTURE_PULSE_SERVER:-unix:$I/no-sound-server/native}
export COLORTERM=truecolor   # record-tape.py sets TERM=xterm-256color; without this bzz 0.17 draws 256 colours
# A random PulseAudio cookie in the scratch home. bzz 0.17.0 with no cookie
# file anywhere sends an empty one, and PipeWire's pulse server refuses the
# handshake (error 3, invalid): the join then says "needs PipeWire or
# PulseAudio running" (capture/logs/debug-sound-*.log). PipeWire does not
# check the cookie's value; it only has to be there.
[ -s "$I/config/pulse/cookie" ] || { mkdir -p -m 700 "$I/config/pulse"; head -c 256 /dev/urandom > "$I/config/pulse/cookie"; chmod 600 "$I/config/pulse/cookie"; }
