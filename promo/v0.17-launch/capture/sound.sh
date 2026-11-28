#!/usr/bin/env bash
# sound.sh serve <dir> <who> | record <dir> <seconds> | stop <dir>
# A sound server in a disposable container for one bzz of the huddle take,
# never this machine's own sound: the repository's
# scripts/test-audio-containers.sh `serve <dir> pipewire` (a PipeWire session
# in the bzz-audio-pipewire-debian image, no network, no /dev/snd, a null
# sink as the speaker), then, as its `tone` mode does with 440 Hz, a second
# null sink whose monitor is the default microphone, fed in a loop with
# <dir>/voice.f32: the generated voice-like signal of voice.py for <who>.
# Prints the PULSE_SERVER for that bzz.
set -euo pipefail
. "$(dirname "$0")/env.sh"
cmd=$1; dir=$2
case $cmd in
serve)
  who=$3
  mkdir -p "$dir"
  python3 "$C/voice.py" "$dir/voice.f32" "$who" > "$dir/voice.log"
  server=$("$AUDIO" serve "$dir" pipewire)
  name=bzz-sound-$(cd "$dir" && pwd | tr -d '\n' | cksum | cut -d' ' -f1)
  docker exec -d "$name" bash -c '
    pactl load-module module-null-sink sink_name=bzz_mic rate=48000 channels=1 >/dev/null
    pactl set-default-source bzz_mic.monitor
    while :; do pacat --raw --format=float32le --rate=48000 --channels=1 --latency-msec=20 -d bzz_mic /sound/voice.f32; done'
  for _ in $(seq 1 50); do
    docker exec "$name" sh -c 'pactl info 2>/dev/null | grep -q "Default Source: bzz_mic.monitor"' && break; sleep 0.1
  done
  docker exec "$name" sh -c 'pactl info | grep -E "Server Name|Default Sink|Default Source"' > "$dir/server.txt"
  printf '%s\n' "$server";;
record) "$AUDIO" record "$dir" "$3";;
stop) "$AUDIO" stop "$dir";;
*) echo "usage: sound.sh serve <dir> <who> | record <dir> <s> | stop <dir>" >&2; exit 2;;
esac
