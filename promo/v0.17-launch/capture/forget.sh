#!/usr/bin/env bash
# Delete every generated key, passphrase and profile of the takes (after the
# expectations and the scan): the kit's fixture and scratch home, $R (Sam,
# the agent rehearsal, the demo's shell home, the sound folders).
. "$(dirname "$0")/env.sh"
rm -rf "$W/fixture" "$W/home" "$R"
ls -d "$W/fixture" "$W/home" "$R" 2>/dev/null || echo "removed: six/fixture, six/home, $R"
