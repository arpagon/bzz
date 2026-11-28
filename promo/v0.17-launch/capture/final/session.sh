#!/usr/bin/env bash
# session.sh: the final take of lines 6 and 7, under the relay harness lock,
# held only for this run.
#   1. MODE=rehearsal: fresh relay and fixture, Scout on the scripted
#      stand-in; warmup, mention, hands (and palette-b, N1's other query);
#      the expectations and the byte scan. If any fails: stop here, before
#      any model turn.
#   2. MODE=real, immediately after: a fresh relay and fixture again, Scout on
#      openai-codex/gpt-6.1-sol through Pi's own sign-in; warmup (no turn),
#      mention (turn 1), hands (turn 2). Each once: no retry.
# Then the teardown, shown. The real tapes' expectations and scan are run
# by the caller before ../forget.sh-style deletion (rm -rf $R).
set -uo pipefail
A=$(cd "$(dirname "$0")" && pwd)
if [[ -z "${FILM17_LOCK_HELD:-}" ]]; then
  echo "waiting for the relay harness lock $(date -u +%T)"
  FILM17_LOCK_HELD=1 exec flock "/tmp/bzz-test-relay-$(id -u).lock" "$0" "$@"
fi
export MODE=rehearsal
. "$A/env.sh"
echo "lock held $(date -u +%T)"
ss -ltn | grep -q ':3030 ' && { echo "port 3030 is taken by something not ours: stopping"; exit 1; }
docker ps --format '{{.Names}}' | grep -q '^buzz-harness' && { echo "buzz-harness runs and is not ours: stopping"; exit 1; }
teardown() {
  tmux kill-session -t dawn-relay 2>/dev/null || true; tmux kill-session -t bzz-keep 2>/dev/null || true
  for n in BUZZ_RATE_LIMIT_HUMAN_MESSAGES_PER_MIN BUZZ_RATE_LIMIT_HUMAN_WS_EVENTS_PER_SEC \
    BUZZ_MEMBERSHIP_SNAPSHOT_ENABLED BUZZ_MEMBERSHIP_PUBLIC_ENABLED; do tmux set-environment -gu "$n" 2>/dev/null || true; done
  (cd "$PIN" && docker compose -p buzz-harness -f docker-compose.harness.yml down -v) >> "$A/run/teardown.log" 2>&1 || true
  echo "--- teardown $(date -u +%T)"
  docker ps -a --format '{{.Names}}' | grep -E '^(buzz-harness|bzz-sound)' || echo "(no buzz-harness or bzz-sound container)"
  ss -ltn | grep ':3030 ' || echo "(port 3030 free)"
}
trap teardown EXIT
mkdir -p -m 700 "$A/run" "$A/tapes" "$A/rehearsal/tapes"
python3 "$A/make-shots.py"
scan() {  # scan.py with this fixture's keys and passphrase
  local st=(); [[ -f $F/state.json ]] && st=(--state "$F/state.json")
  python3 "$C/scan.py" "${st[@]}" --passphrase "$F/passphrase" "$@"
}

# 1. The rehearsal, with the stand-in.
echo "=== rehearsal $(date -u +%T)"
MODE=rehearsal "$A/setup.sh" > "$A/run/setup-rehearsal.log" 2>&1 || { echo "rehearsal setup failed"; tail -30 "$A/run/setup-rehearsal.log"; exit 1; }
grep -A6 '^config:' "$A/run/setup-rehearsal.log" | sed "s|$R|\$R|g"
for s in warmup mention hands palette-b; do
  MODE=rehearsal "$A/shoot.sh" $s > "$A/run/rehearsal-$s.log" 2>&1; echo "rehearsal $s exit $? $(date -u +%T)"
done
MODE=rehearsal "$A/bzz.sh" agent show Scout > "$A/run/agent-show-rehearsal.txt" 2>&1 || true
if ! MODE=rehearsal "$A/expect.sh" > "$A/run/expect-rehearsal.txt" 2>&1; then
  cat "$A/run/expect-rehearsal.txt"; echo "REHEARSAL FAILED: stopping before any model turn"; exit 1; fi
cat "$A/run/expect-rehearsal.txt" | cut -c1-110
(cd "$C" && scan final/rehearsal/tapes/*.jsonl) > "$A/run/scan-rehearsal.txt" 2>&1 || { cat "$A/run/scan-rehearsal.txt"; echo "REHEARSAL SCAN HIT: stopping"; exit 1; }
echo "rehearsal ok, scan clean"

# 2. The real session, immediately after: two model turns, no retry.
export MODE=real
. "$A/env.sh"
echo "=== real $(date -u +%T)"
"$A/setup.sh" > "$A/run/setup-real.log" 2>&1 || { echo "real setup failed (no turn spent)"; tail -30 "$A/run/setup-real.log" | sed "s|$R|\$R|g"; exit 1; }
grep -A6 '^config:' "$A/run/setup-real.log" | sed "s|$R|\$R|g"
"$A/shoot.sh" warmup > "$A/run/real-warmup.log" 2>&1; rc=$?; echo "real warmup exit $rc $(date -u +%T)"
[[ $rc == 0 ]] || { tail -20 "$A/run/real-warmup.log"; echo "warmup failed: stopping before any model turn"; exit 1; }
echo "turn 1 (mention) sent about $(date -u +%T)"
"$A/shoot.sh" mention > "$A/run/real-mention.log" 2>&1; echo "real mention exit $? $(date -u +%T)"
echo "turn 2 (hands) sent about $(date -u +%T)"
"$A/shoot.sh" hands > "$A/run/real-hands.log" 2>&1; echo "real hands exit $? $(date -u +%T)"
"$A/bzz.sh" agent show Scout > "$A/run/agent-show-real.txt" 2>&1 || true
"$A/expect.sh" > "$A/run/expect-real.txt" 2>&1; echo "real expectations exit $?"; cut -c1-110 "$A/run/expect-real.txt"
(cd "$C" && scan final/tapes/*.jsonl) > "$A/run/scan-real.txt" 2>&1; echo "real scan exit $?"; cat "$A/run/scan-real.txt"
