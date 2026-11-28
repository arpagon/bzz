#!/usr/bin/env bash
# MODE=… bzz.sh [args…]: the published 0.17.0 binary in the take's own
# environment (env.sh), with the disposable passphrase on descriptor 3.
. "$(dirname "$0")/env.sh"
bzz_env
export BZZ_PASSPHRASE_FD=3
cd "$P"
exec "$B" "$@" 3<"$F/passphrase"
