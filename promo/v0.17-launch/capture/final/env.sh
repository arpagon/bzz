# source: the disposable profile of the final take of lines 6 and 7 (task
# film17-B), in one of two modes, chosen by MODE:
#   MODE=rehearsal  Scout's model is the scripted stand-in (film-model.mjs),
#                   Pi's folder an empty one: no model, no sign-in.
#   MODE=real       Scout's model is openai-codex/gpt-6.1-sol through the
#                   owner's own Pi sign-in, as the owner allowed for two turns
#                   (brief film17-B, 3): $P/pi is a link to Pi's folder, passed
#                   to bzz as PI_CODING_AGENT_DIR, the way promo/v0.16-launch/
#                   capture/env.sh did. Nothing here reads, copies or prints
#                   what is in that folder.
# Everything else a bzz of this take reads or writes is under $P (/tmp, mode
# 700): its own home and XDG folders, no session bus, no keychain, no sound
# server (PULSE_SERVER at a socket that does not exist), true colour.
. "$(dirname "${BASH_SOURCE[0]}")/../env.sh"
A=$C/final                       # this folder (scripts, shots, tapes, run)
MODE=${MODE:?rehearsal or real}
case $MODE in rehearsal|real) ;; *) echo "MODE must be rehearsal or real" >&2; exit 2;; esac
P=$R/agent                       # the profile root: here/ (promo_fixture), home, node, model, site, pi
F=$P/here
TAPES=$A/tapes; [[ $MODE == rehearsal ]] && TAPES=$A/rehearsal/tapes
PI_DIR_OF_OWNER=${PI_DIR_OF_OWNER:-}       # MODE=real only (Pi's own folder); linked, never read
[[ $MODE == real && -z $PI_DIR_OF_OWNER ]] && { echo "MODE=real needs PI_DIR_OF_OWNER, only when its owner allowed the take" >&2; exit 2; }
MODEL=openai-codex/gpt-6.1-sol; [[ $MODE == rehearsal ]] && MODEL=scripted/scripted
bzz_env() {
  export HOME=$P/home XDG_CONFIG_HOME=$P/home/c XDG_DATA_HOME=$P/home/d XDG_STATE_HOME=$P/home/s XDG_CACHE_HOME=$P/home/k XDG_RUNTIME_DIR=$P/home
  export BZZ_CONFIG_DIR=$F/config BZZ_DATA_DIR=$F/data BZZ_CACHE_DIR=$F/cache
  export BZZ_NODE=$P/node/bin/node PI_CODING_AGENT_DIR=$P/pi npm_config_cache=$H/npm-cache
  export BZZ_GROK=$P/absent BZZ_CODEX=$P/absent BZZ_CLAUDE=$P/absent
  export PULSE_SERVER=$NOSOUND COLORTERM=truecolor
  export PATH=$P/node/bin:/usr/bin:/bin
  unset SSH_AUTH_SOCK DBUS_SESSION_BUS_ADDRESS DISPLAY WAYLAND_DISPLAY BZZ_AGENT_HOST_SCRIPTED_MODEL
}
