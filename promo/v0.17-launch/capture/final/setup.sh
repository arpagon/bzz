#!/usr/bin/env bash
# MODE=rehearsal|real setup.sh: a fresh pinned relay + the films' generated
# community (Ada, Lin, Sam, You in "Studio", #team owned by You) + a local
# agent Scout on bzz's real Pi Durable host, added to #team and granted one
# generated folder `site` (a test.sh that prints three checks).
#   rehearsal: Scout's model is the scripted stand-in (film-model.mjs)
#   real:      Scout's model is openai-codex/gpt-6.1-sol, Pi's own sign-in
# Run under the relay lock (session.sh takes it).
set -euo pipefail
. "$(dirname "$0")/env.sh"
unset CARGO_TARGET_DIR
export PROMO_WORK=$A BZZ_CHECKOUT=$CHECKOUT
mkdir -p -m 700 "$A/run" "$TAPES"
ln -sfn "$PIN" "$A/buzz-pin"
tmux kill-session -t dawn-relay 2>/dev/null || true
(cd "$PIN" && docker compose -p buzz-harness -f docker-compose.harness.yml down -v >/dev/null 2>&1) || true
"$C/kit/start-relay.sh" > "$A/run/start-relay-$MODE.log" 2>&1
rm -rf "$P"; mkdir -p -m 700 "$R" "$P" "$P/home" "$P/node/bin"
mkdir -p "$H/npm-cache"
if [[ $MODE == real ]]; then
  # The one thing of the owner's: Pi's folder, by a link (rm of $P removes the link only).
  ln -s "$PI_DIR_OF_OWNER" "$P/pi"
  printf '#!/bin/sh\nexec %s "$@"\n' "$REAL_NODE" > "$P/node/bin/node"
else
  mkdir -m 700 "$P/pi" "$P/model"; cp "$A/film-model.mjs" "$P/model/"
  cat > "$P/node/bin/node" <<SH
#!/bin/sh
BZZ_AGENT_HOST_SCRIPTED_MODEL='$P/model/film-model.mjs'
export BZZ_AGENT_HOST_SCRIPTED_MODEL
exec '$REAL_NODE' "\$@"
SH
fi
printf '#!/bin/sh\nexec %s "$@"\n' "$REAL_NPM" > "$P/node/bin/npm"
chmod 755 "$P/node/bin/node" "$P/node/bin/npm"
mkdir -p "$P/site/dist"
printf '#!/bin/sh\n# the checks of the site\necho "links ......... ok"\necho "spelling ...... ok"\necho "build ......... ok"\necho "3 checks passed"\n' > "$P/site/test.sh"
chmod +x "$P/site/test.sh"; echo '<h1>Studio</h1>' > "$P/site/dist/index.html"; echo '# Studio site' > "$P/site/README.md"
"$FIX" seed "$F" "$PIN" "$KIT/assets/avatars"
sed -i 's/^thread_width = .*/thread_width = 56/' "$F/config/config.toml" || true
python3 "$C/answer.py" y "$F/passphrase" -- "$A/bzz.sh" agent new Scout --harness pi-durable --model "$MODEL" \
  --instructions "You are Scout, the team's assistant. Answer in one or two short lines." --no-packages --yes
python3 "$C/answer.py" y "$F/passphrase" -- "$A/bzz.sh" agent add Scout team
python3 "$C/answer.py" y "$F/passphrase" -- "$A/bzz.sh" agent edit Scout --folder "site=$P/site:rw:exec"
"$FIX" history "$F" "$REPO_SRC/site/public/assets/og.png"
"$A/bzz.sh" paths
echo "fixture ready ($MODE)"
