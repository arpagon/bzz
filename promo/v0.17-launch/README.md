# bzz v0.17 launch film (HyperFrames composition)

The launch film for v0.17.0: 55.0 s, 1920×1080, 30 fps, narrated (voice:
Fish Audio Drama 3), music generated with ACE-Step 1.5, captions burned in.
It is the [v0.16 film](../v0.16-launch/README.md) with the same voice, music,
look and cut. The two v0.16 apps lines are out (the apps have their own
film); two v0.17 lines come in, and every product shot is recorded again on
the published `bzz 0.17.0`, because v0.17 changed how bzz looks:

| Film time | Line | Shot |
|---|---|---|
| 13.3–16.55 s | **One key finds and runs anything.** (new) | `palette`: `Ctrl+K` over `#team`, the palette with each action's key, `des` typed, `# design` first, `Enter`: `#design` opens |
| 16.55–21.35 s | Your history lives on your disk, … even offline. | `offline` (moves from 13.3 s) |
| 21.35–25.55 s | Mention an agent, and its reply lands right in the thread. | `mention` (moves from 18.1 s) |
| 25.55–28.85 s | You decide what each agent is allowed to do. | `hands` (moves from 22.3 s) |
| 28.85–31.85 s | Jump into a huddle, with real audio. | **new picture**, `huddle`: a real call between two bzz clients, You and Sam: the join dialog with your own microphone heard locally, `y`, the lanes (`2 in the call · Sam is speaking`), `m`, both live |
| 31.85–37.25 s | Images and custom emoji, … in sixty themes. | `media` |
| 37.25–39.85 s | Your keys stay in your keychain. | `identity` |
| 39.85–44.85 s | **Try it right now: type bzz demo. No account needed.** (new) | `demo`: `bzz demo` typed at an empty shell, `Enter`, the generated team, the status line `DEMO · generated, offline` |
| 44.85–55.0 s | bzz. Install it with one line. | the end card, with `$ bzz demo · try it · no account` under the install line (starts 0.25 s later than v0.16's: below) |

Lines 1–4 keep their v0.13–v0.16 film times. The new lines were cloned from
the same narrator take and inserted after line 4 and after line 10
(`runs/experiments/promo-video/film-v017/voice/`): one Drama 3 batch of
eight takes, each confirmed word for word by local ASR. N2's takes are
4.40–4.75 s of speech, so its slot is 5.0 s and the end card starts at
44.85 s instead of 44.6 s. Made with the
[`bzz-promo-video`](../../.agents/skills/bzz-promo-video/SKILL.md) skill.

| Path | Content |
|---|---|
| `index.html` | the composition: captions, camera, key chips, logo reveal, end card |
| `assets/tapes/{overview,keyboard,palette,offline,huddle,media,identity}.jsonl` | terminal tapes of the **published** `bzz 0.17.0` Linux archive (`bzz-x86_64-unknown-linux-gnu.tar.xz`, sha256 `2c4492cb…`, checked against the release's `sha256.sum`; binary `37e9e74e…`) on the pinned relay with generated people (`examples/promo_fixture.rs` of the tag), from this folder's copy of the kit (`capture/kit/`, `capture/session-six.sh`) on 2026-11-26. `huddle.jsonl` is You's screen of the two-client call (`capture/shots/` is written by `capture/make-shots.py`; Sam's screen and `sync.json` are kept in the experiment) |
| `assets/tapes/demo.jsonl` | `bzz demo` from an empty shell (`capture/demo-shell.sh`), no relay |
| `assets/tapes/{mention,hands}.jsonl` | one session on a fresh fixture, recorded with `record-live.py`, because a **real model** answers: Scout on Pi Durable with `openai-codex/gpt-6.1-sol` through Pi's own sign-in, two turns, one per shot, none retried (`capture/final/turns.md`), immediately after a full rehearsal of the same session with a scripted stand-in |
| `capture/` | the sessions as they were run, the expectations, the byte scans |
| `scripts/agent-maps.py` | writes the time maps of the agent shots into `index.html` from the tapes' marks, and their key chips; prints the length of each cut |
| `scripts/build-audio.sh` | narration + music → `assets/audio/mix.wav` (−14 LUFS) |
| `lib/` | vendored GSAP 3.15.0, xterm.js 6.0.0 + image and unicode11 addons, `tape-replay.js` (the skill's, unchanged) |

## Honest edits, shot by shot

Every edit is inside one take; nothing is reordered. A map is
`[film s, tape s]`, linear between, held outside.

- **N1** (`palette`, no cut): the take from 0.12 s before `Ctrl+K`; the
  palette unfolding and `des` typed at about 1.8× (tape 7.8–9.6 s in 1.0 s),
  the list settling at about 2.4× (9.6–11.5 s in 0.8 s); `Enter` at film
  15.12 s; then 1.45 s at its own speed: `#design` open. The list for `des`
  has rows under `# design` that are bzz's fuzzy matches (`Delete sidebar
  section`, rows marked `shell only`): approved as they are. Another query,
  `design`, gives three rows (`# design`, `Federated sign-in`, `Search
  messages for «design»`): recorded as `palette-b` in the rehearsal session
  and **not used**, because that fixture's `#team` behind the palette
  already shows the mentions of lines 6 and 7, which come later in the film.
- **Line 5** (`offline`): the take at its own speed from tape 6.9 s; the
  relay goes at 7.7 s and the banner `⚠ offline · showing what is saved
  here · bzz retries on its own` appears; held 0.5 s; **a cut of 1.4 s**
  (8.3–9.7 s: nothing changes on screen); `/load test` typed and the relay
  search at about 4.4× (9.7–12.75 s in 0.7 s); then `offline · local
  results`, `remote search unavailable; showing local results`, `Load test
  passed.` at 0.76× (12.75–14.8 s in 2.7 s). From 7.7 s to 12.7 s and
  again from 14.85 s bzz's status line says `network error: IO error:
  Connection refused (os error 111)`: the camera stays on the upper part of
  the screen for the whole line (from 16.55 s to the rest at 21.0 s), so the
  status line is never in frame while it says that, and the map ends at
  14.8 s. Nothing is painted over.
- **Line 6** (`mention`): the picker and the message typed at about 2×;
  `Enter`; **a cut of 3.36 s** over the model's answer (the take: 3.86 s from
  `Enter` to `↳ 1 reply`); the reply count; **a cut of 1.18 s** (`G`,
  `Enter`); the thread, `◆ Scout · managed by you`, `17 × 23 = 391.`, at
  its own speed.
- **Line 7** (`hands`): starts on the line at the top `Scout asks to run a
  command in /mnt/site (#team (a thread)) · Ctrl-Y to see and answer it`
  (the mention typed before it is not shown); `Ctrl-Y` and the dialog read
  at about 2.7×; `a`; `allowed: Scout runs its command in /mnt/site`; from
  `a` to the reply count (the command running and the model answering,
  2.33 s of the take) at about 3.3×. The model's reply, "./test.sh passed:
  links, spelling, and build — all 3 checks OK.", is in the take but not in
  the film, as v0.16's line 7.
- **Line 8** (`huddle`): the join dialog with your microphone's lane moving
  at about 3×; `y`; the lanes at about 2× (you muted, `Sam is speaking`);
  **a jump cut of 5.3 s** inside the take (the `m` you press is inside it;
  its chip is at the cut); then 1.45 s at its own speed, both lanes live,
  `you are in the call · LIVE (others hear you)`.
- **Line 9, line 10**: the v0.16 maps (the kit's timelines did not change).
- **N2** (`demo`): `bzz demo` typed at about 1.4×; `Enter` at film 40.79 s;
  bzz's start at its own speed (the first full screen is in the bytes
  0.56 s after `Enter`); then the rest of the take at 1.16×.
- Chips: `Ctrl+K`, `⏎` (N1), `Ctrl-Y`, `a` (line 7), `y`, `m` (line 8), `⏎`
  (N2), at the film seconds of the keys in the maps; line 4's as v0.16's.

## What is real in the huddle

Two published `bzz 0.17.0` binaries (You and Sam, generated people of the
fixture, each in its own profile) in one huddle on the pinned relay. Each
speaks the PulseAudio protocol to its own **PipeWire 1.4.2 in a container**
(no network, no `/dev/snd`, a null sink as speaker; the repository's
`scripts/test-audio-containers.sh serve … pipewire`). Each microphone is a
null sink's monitor playing, in a loop, a **generated voice-like signal**
(`capture/voice.py`: a harmonic source with vowel formants at syllable rate,
in phrases with pauses; Sam at 118 Hz, You at 196 Hz; no words, no person).
Sam's lane moves from audio that left Sam's sound server, was encoded by
Sam's bzz, crossed the relay and was decoded by yours: what your container's
speaker played during the call follows Sam's speech-and-pause pattern with a
correlation of 0.91 and has Sam's pitch, 118 Hz (gate 1's
`capture/analyse-played.py`). Not real: the voices (generated) and the
devices (null sinks). "With real audio" is true of this picture; the film
never says "voices".

## QA (candidate, 2026-11-28)

- **Format**: 1920×1080, 30 fps, 1,650 frames, H.264 High + AAC LC 48 kHz
  stereo, 55.0 s.
- **Loudness**: −14.2 LUFS integrated, −1.0 dBTP true peak (the mix alone:
  −14.2 LUFS, −1.0 dB).
- **Two renders**: audio identical (MD5 `d4829dcd…`); 1,488 of 1,650 frames
  identical; the other 162 are in the huddle (28.9–31.9 s) and the demo
  (42.0–44.83 s), worst frame 50.0 dB, average of the differing frames
  about 65 dB: invisible (v0.16: 323 frames, worst 49.1 dB). An earlier
  render pair of this composition differed in 425 frames, worst 41.7 dB, at
  the one frame where the palette shot fades in and its Sixel image was
  decoded one frame later in one render; it is the same known xterm image
  timing the v0.13 and v0.16 films showed.
- **`hyperframes check`**: runtime, layout (one info: the window overflows
  the canvas during push-ins, as intended), motion, contrast (40/40), craft
  and audio pass; the four lint errors are the vendored xterm.js ones
  recorded for v0.13 and v0.16 (`Math.random`, `Date.now`,
  `performance.now`, `requestAnimationFrame`).
- **Text size**: every push-in is 1.2× to 1.8×, so a terminal row is 28 px
  or more while pushed (23.5 px at rest, as in v0.16); the end card's small
  note is 28 px (the check's floor).
- **Expectations**: the model-free tapes, 18 of 18 `ok`
  (`capture/expect-six.sh`); the rehearsal session 10 of 10
  (`capture/final/expect-rehearsal.txt`); the real session 6 of 7
  (`capture/final/expect-real.txt`): the one miss is the stand-in's wording
  `3 checks passed`, where the model wrote "all 3 checks OK".
- **Privacy**: a frame every second was looked at for privacy and claims.
  The tapes' bytes were searched (`capture/scan.py`, `capture/scan/`):
  generated people and keys only, no passphrase, no path of the recording
  machine but `/tmp/bzz-film17/agent/site` (line 7's folder, on screen in
  the command dialog, as v0.16's `/tmp/bzz-film16/site`), no sign-in shape.
  A planted copy with a home path, a fixture's secret key, the passphrase, a
  token shape, an e-mail address, Pi's folder and an account-id shape was
  caught (exit 1).

The audio inputs are synthesis masters and are not committed;
`build-audio.sh` reads them from the owner's experiments or `VOICE=` /
`MUSIC=`.

```sh
export HYPERFRAMES_NO_TELEMETRY=1 DO_NOT_TRACK=1
scripts/build-audio.sh
npx -y hyperframes@0.9.13 check
npx -y hyperframes@0.9.13 render -o renders/film.mp4
```

The agent cannot hear: the owner's ear is the check of the two new lines.
