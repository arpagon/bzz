#!/usr/bin/env bash
# The model-free takes of the v0.17 film, on the published 0.17.0 binary and
# the pinned relay, under the relay harness lock:
#   the kit's six (overview, keyboard, offline, media, huddle, identity) + palette
#   (kit/shoot-all.sh, this folder's copy), then huddle2: You and Sam, each a
#   bzz 0.17.0 with its own sound server in a container whose microphone plays
#   a generated voice-like signal (sound.sh, voice.py), in one call on the relay.
# Then the teardown, shown; the expectations and the byte scan run after
# (expect-six.sh, scan.py), before the keys are deleted (forget.sh).
set -uo pipefail
C=$(cd "$(dirname "$0")" && pwd)
if [[ -z "${FILM17_LOCK_HELD:-}" ]]; then
  echo "waiting for the relay harness lock $(date -u +%T)"
  FILM17_LOCK_HELD=1 exec flock "/tmp/bzz-test-relay-$(id -u).lock" "$0" "$@"
fi
. "$C/env.sh"
echo "lock held $(date -u +%T)"
ss -ltn | grep -q ':3030 ' && { echo "port 3030 is taken by something not ours: stopping"; exit 1; }
docker ps --format '{{.Names}}' | grep -q '^buzz-harness' && { echo "buzz-harness runs and is not ours: stopping"; exit 1; }
teardown() {
  "$C/sound.sh" stop "$R/sound-you" 2>/dev/null; "$C/sound.sh" stop "$R/sound-sam" 2>/dev/null
  tmux kill-session -t dawn-relay 2>/dev/null || true
  tmux kill-session -t bzz-keep 2>/dev/null || true
  for n in BUZZ_RATE_LIMIT_HUMAN_MESSAGES_PER_MIN BUZZ_RATE_LIMIT_HUMAN_WS_EVENTS_PER_SEC \
    BUZZ_MEMBERSHIP_SNAPSHOT_ENABLED BUZZ_MEMBERSHIP_PUBLIC_ENABLED; do tmux set-environment -gu "$n" 2>/dev/null || true; done
  (cd "$PIN" && docker compose -p buzz-harness -f docker-compose.harness.yml down -v) >> "$W/run/teardown.log" 2>&1 || true
  echo "--- teardown $(date -u +%T): containers named buzz-harness* or bzz-sound* (none is down)"
  docker ps -a --format '{{.Names}}' | grep -E '^(buzz-harness|bzz-sound)' || echo "(none)"
  echo "--- port 3030"; ss -ltn | grep ':3030 ' || echo "(free)"
}
trap teardown EXIT
mkdir -p -m 700 "$R" "$W" "$W/run" "$W/bin"
ln -sfn "$PIN" "$W/buzz-pin"
ln -sfn "$H/release/bzz-x86_64-unknown-linux-gnu" "$W/bin/bzz-x86_64-unknown-linux-gnu"
echo 'pcm.!default { type null }' > "$W/null-asound.conf"
python3 "$C/make-shots.py"
export PROMO_WORK=$W PROMO_FIXTURE=$FIX REPO_SRC KITS=$KIT/scripts KITA=$KIT/assets BZZ_CHECKOUT=$CHECKOUT
unset CARGO_TARGET_DIR
rm -rf "$W/tapes" "$W/fixture"
# Sound servers in containers, one per person, before anything joins a call.
echo "sound you: $("$C/sound.sh" serve "$R/sound-you" you | tee "$R/pulse-you")"
echo "sound sam: $("$C/sound.sh" serve "$R/sound-sam" sam | tee "$R/pulse-sam")"
# bzz paths in the kit's scratch home: every path inside the work folder.
( . "$C/kit/isolate.sh"; BZZ_CONFIG_DIR=$W/fixture/config BZZ_DATA_DIR=$W/fixture/data BZZ_CACHE_DIR=$W/fixture/cache "$B" paths ) > "$W/run/paths.txt" 2>&1
cat "$W/run/paths.txt"
HUDDLE_PULSE_SERVER=$(cat "$R/pulse-you") "$C/kit/shoot-all.sh" > "$W/run/shoot-all.log" 2>&1 </dev/null
echo "shoot-all exit $? $(date -u +%T)"; tail -5 "$W/run/shoot-all.log"
# huddle2: Sam's profile from the same fixture, then the call.
rm -rf "$R/sam"; "$PEOPLE" profile "$W/fixture" sam "$R/sam" | sed "s|$R|\$R|"
"$C/bzz-as.sh" sam paths > "$W/run/paths-sam.txt" 2>&1; cat "$W/run/paths-sam.txt"
install -m 600 "$C/shots/huddle2.json" "$W/run/huddle2.session.json"
( "$C/sound.sh" record "$R/sound-you" 75 ) & rec=$!
uv run --quiet --script "$KIT/scripts/record-multi.py" --session "$W/run/huddle2.session.json" --out-dir "$W/tapes/huddle2" > "$W/run/huddle2.log" 2>&1
echo "huddle2 exit $? $(date -u +%T)"; tail -5 "$W/run/huddle2.log"
wait $rec; cp "$R/sound-you/played.f32" "$W/run/huddle2-you-played.f32" 2>/dev/null
cp "$R/sound-you/voice.f32.json" "$W/run/voice-you.json"; cp "$R/sound-sam/voice.f32.json" "$W/run/voice-sam.json"
for d in you sam; do echo "server $d: $(tr '\n' ' ' < "$R/sound-$d/server.txt")"; done
