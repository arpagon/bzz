# The takes of the v0.17 film, as they were run

These scripts recorded the film's tapes, in the ignored experiment
`runs/experiments/promo-video/film-v017/capture/`: the model-free tapes on
2026-11-26 (task film17-A, gate 1), the agent take on 2026-11-28 (task
film17-B). They are kept as a record. The recording machine's own paths are
variables in `env.sh` (`BZZ_CHECKOUT`, `FILM_HEAVY`, `FILM_BUILD`) and
`final/env.sh` (`PI_DIR_OF_OWNER`, for the real-model take only).

Every bzz here runs the published `bzz 0.17.0` Linux archive, with a scratch
home (`HOME`, `XDG_*`), no session bus, `COLORTERM=truecolor`, and
`PULSE_SERVER` at a sound server in a container or at a socket that does not
exist. Where a huddle is joined, the scratch home holds a random PulseAudio
cookie: bzz 0.17.0 with no cookie file sends an empty one, and PipeWire's
pulse server refuses it (`kit/isolate.sh`).

- `env.sh`: the paths; `$R` = `/tmp/bzz-film17` for disposable profiles.
- **The model-free tapes.** `session-six.sh` (relay lock held for the run;
  refuses a taken port 3030 or a foreign `buzz-harness`): two sound servers
  in containers (`sound.sh`, which feeds each microphone with `voice.py`'s
  generated voice-like signal), the kit's `shoot-all.sh` (this folder's
  copy in `kit/`, its diff against the skill in `kit-paths.diff`: fresh
  relay and fixture, `overview`, `keyboard`, `offline`, `media`, `palette`,
  the kit's `huddle`, `identity`), then Sam's profile (`film_people.rs`,
  built beside `promo_fixture`) and the two-client call with the kit's
  `record-multi.py` (`make-shots.py` writes `shots/huddle2.json` and
  `kit/shots/palette.json`; `bzz-as.sh` runs You or Sam). `expect-six.sh`:
  what each tape must show. `analyse-played.py`: what your container's
  speaker played during the call, against Sam's microphone.
- **`bzz demo`.** `demo-shell.sh`: an empty home, `bzz` on PATH, a shell;
  recorded with the kit's `record-tape.py` and `shots/demo.json`.
- **The agent take** (`final/`): `session.sh` holds the relay lock for one
  run of two phases. `MODE=rehearsal`: a fresh relay and fixture, Scout on
  bzz's real Pi Durable host with the scripted stand-in `film-model.mjs`
  (no model, an empty Pi folder), `warmup`, `mention`, `hands`, `palette-b`,
  the expectations and the byte scan; if anything fails, it stops before
  any model turn. `MODE=real`, at once after it: a fresh relay and fixture
  again, Scout on `openai-codex/gpt-6.1-sol` with Pi's own folder reached
  only through a link `$P/pi`, passed to bzz as `PI_CODING_AGENT_DIR`
  (nothing reads, copies or prints what is in it); `warmup` (no turn),
  `mention` (turn 1), `hands` (turn 2), each once. `setup.sh`,
  `make-shots.py` (the timelines, for `record-live.py`), `shoot.sh`,
  `bzz.sh`, `expect.sh`; `turns.md`: the two turns spent;
  `expect-rehearsal.txt`, `expect-real.txt`: their results.
- `scan.py`: searches every tape's bytes for this machine and its owner
  (`SCAN_EXTRA` adds names not written here), the fixture's secret keys and
  passphrase, and the shapes of keys, tokens, e-mail addresses, sign-in
  files and account ids; `scan/`: its results, and the planted control.
- `answer.py`, `forget.sh`: setup helpers; `forget.sh` deletes the profiles
  (keys, passphrases) after the scan.
