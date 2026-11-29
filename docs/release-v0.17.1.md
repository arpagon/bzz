# bzz v0.17.1 — Huddle audio where no PulseAudio cookie exists

**Status:** Released 2026-11-28, by the owner's approval. One fix on top of
[v0.17.0](release-v0.17.0.md), whose notes still describe everything else.
What was proven, how, and what was not:
[`validation-v0.17.1/cookie.md`](validation-v0.17.1/cookie.md); what was
checked on the published files:
[`validation-v0.17.1/published.md`](validation-v0.17.1/published.md).

## What it fixes

**On Linux, joining a huddle works when no PulseAudio cookie file exists.**

bzz speaks the sound server's protocol itself (PulseAudio's, which PipeWire
answers too). That protocol starts with a cookie. bzz 0.17.0 read it from
the files other programs use, and **when none of them existed it sent an
empty cookie, which both PipeWire and PulseAudio refuse**. Joining a
huddle, and `:huddle devices`, then said "huddle audio needs PipeWire or
PulseAudio running" on a machine where one was running.

- **Who met it.** A cookie file exists once any program built on the
  PulseAudio library has run in that home (a browser, a desktop's volume
  control, `pactl`), so most desktop sessions were not affected. It bit a
  PipeWire session where none has run yet (a minimal window manager, a
  fresh account, a server, a container, a bzz started with a home of its
  own) and, by what its configuration says, WSL.
- **What bzz does now.** What that library does: it sends the first 256
  bytes of a cookie file, and 256 zero bytes when there is none. bzz still
  writes nothing outside its own folders. It also asks the socket for its
  own credentials, so that a PulseAudio of the same user lets it in by its
  user id.
- **A truer message.** When a sound server answers and refuses bzz (a
  PulseAudio of another user that wants its own cookie), joining says "the
  sound server refused bzz: check PULSE_COOKIE", and no longer that a
  server is missing.

Found while a huddle was recorded with sound servers in containers, whose
homes had no cookie. bzz's own tests had missed it because a tool wrote a
cookie into the test's home before each run; the container tests now run
every server with no cookie anywhere, and fail if one appears.

## What changes for people who already use bzz

Nothing but the above. No migration (schema 23), no new setting, no new
crate (`rustix`, already used, gains its `net` feature). The agent host is
unchanged, so a `pi-durable` agent's install is kept. macOS and Windows are
not touched: the code is Linux's.

## Known limits

Those of [v0.17.0](release-v0.17.0.md#known-limits), and of this fix:

- It was proven with sound servers in containers (PipeWire 1.4 on Debian
  and EL9, PulseAudio 17), with null devices: **not on a desktop session
  with a real card, and not on WSL**, whose case is modelled by a
  PulseAudio of another user that allows anonymous clients.
- A whole join on a relay was not repeated with this build: the fix is in
  the device layer a join opens first, and that is what was run.

## Verify the downloads

As for every release ([`releasing.md`](releasing.md)):

```sh
sha256sum -c sha256.sum --ignore-missing
gh attestation verify bzz-x86_64-unknown-linux-gnu.tar.xz --repo arpagon/bzz
tar xf bzz-x86_64-unknown-linux-gnu.tar.xz && ./bzz-x86_64-unknown-linux-gnu/bzz --version   # bzz 0.17.1
```
