# source: paths and disposable profiles of the v0.17 film's gate-1 rehearsal.
# Every bzz started from here gets a home of its own under $R (/tmp, mode
# 700) or under the kit's work folder, no session bus, no keychain but the
# identity shot's private one, and PULSE_SERVER pointed at a sound server in
# a container or at a socket that does not exist. The paths of the recording
# machine are variables: BZZ_CHECKOUT, FILM_HEAVY, FILM_BUILD (and, for the
# real-model take only, PI_DIR_OF_OWNER in final/env.sh).
C=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
E=$(cd "$C/.." && pwd)
CHECKOUT=${BZZ_CHECKOUT:?the bzz checkout}
KIT=$CHECKOUT/.agents/skills/bzz-promo-video      # the skill's scripts (read only)
H=${FILM_HEAVY:?the folder of the take for large files (release/, src-v017/, npm-cache/)}
REPO_SRC=$H/src-v017                               # git archive refs/tags/v0.17.0 (caaf69f)
BUILD=${FILM_BUILD:?the examples folder of a cargo target built from src-v017}
FIX=$BUILD/promo_fixture                           # built from $REPO_SRC
PEOPLE=$BUILD/film_people                          # capture/film_people.rs, built beside it
PIN=$CHECKOUT/runs/buzz-pin                        # the pinned relay, already built
B=$H/release/bzz-x86_64-unknown-linux-gnu/bzz      # the published 0.17.0 archive, sha256 2c4492cb…
R=/tmp/bzz-film17                                  # disposable profiles (agent session, Sam, demo)
W=$C/six                                           # the kit's work folder (PROMO_WORK)
LOCK=/tmp/bzz-test-relay-$(id -u).lock
NOSOUND=unix:$R/no-sound-server/native             # a socket that does not exist
REAL_NODE=${REAL_NODE:-$(command -v node)}   # 26.5.0 for the take
REAL_NPM=${REAL_NPM:-$(command -v npm)}      # 11.14.1 for the take
AUDIO=$CHECKOUT/scripts/test-audio-containers.sh   # its images: bzz-audio-*:local
