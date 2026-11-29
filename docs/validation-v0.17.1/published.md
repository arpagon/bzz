# v0.17.1 as published: what the principal checked

2026-11-28 (the release was published at 2026-11-29 00:39 UTC). The fix
itself is proven in [`cookie.md`](cookie.md); this is the release around
it.

## Before the tag

- **The branch**, `t3/cookie` at `a7742cc` (the fix, the principal's
  `SO_PASSCRED` commit and the version): format, both lints, the tests, the
  build without default features, licences and the audit, in a checkout and
  a build directory of its own, in UTC: all green. CI on the pull request:
  22 jobs green on Linux, macOS and Windows.
- **Every scenario on the pinned relay** at 200×50 with the release build
  of that commit: 52 of 52, `t17-sound-call` (a huddle joined through a
  sound server in a container) among them. The relay down after.
- **`main`**: CI green twice in a row, at `5752f5b` (the v0.17 film, no
  code) and at `0262e0a` (this release), with the pinned relay's jobs green
  at `0262e0a`. The annotated tag `v0.17.1` is on `0262e0a`.

One test failed once on the way and passed when run again, on the film's
pull request, which changes no code:
`adapter_session_grant_and_assertions_never_print_or_journal` found no
journal file. The journal's shutdown waits at most a quarter of a second for
its writer, so that leaving bzz never hangs, and the test takes for granted
that the writer finishes in that time. It is the test's assumption, old, and
not fixed here.

## The downloads

- 18 files, `dist-manifest.json` among them this time (v0.17.0 lacks it).
- `sha256sum -c sha256.sum` and each archive's own `.sha256`: all OK.
- `gh attestation verify --repo arpagon/bzz`: OK for the five archives, the
  source archive, the SBOM, both installers, the Homebrew formula and the
  manifest, signed by `release.yml` at `refs/tags/v0.17.1` (`0262e0a`).
- The Linux binaries for x86_64 and arm64 name `libgcc_s`, `libm`, `libc`
  and the loader, and no symbol newer than glibc 2.34.

## Installed from the release

| Where | How | Seen |
|---|---|---|
| `debian:stable-slim`, `ubuntu:22.04`, `ubuntu:24.04`, `almalinux:9-minimal`, `fedora:latest` | `site/public/install.sh`, then the container's network cut | `bzz 0.17.1` in 21 to 40 s with the packages it asks for; `bzz demo` opens, Scout answers a mention, `q`, `y` ends with status 0 |
| macOS 14.8, Intel, a virtual machine, over SSH, a scratch home | the same script | `bzz 0.17.1`; the demo, Scout's answer, a clean exit |
| Windows 11, a virtual machine, a console over SSH | the README's PowerShell line | `bzz 0.17.1` over the 0.17.0 that was there; the demo, the palette, Scout's answer, a clean exit, no folder left |
| `debian:stable-slim`, after the site was deployed | `curl -fsSL https://getbzz.dev/install.sh \| sh` | `bzz 0.17.1` |

On Windows the PowerShell line failed at first, and the cause was the
principal's own harness: it was run as a child of a PowerShell that read its
commands from a pipe, and the child took that pipe as its input. With the
child's input closed it installed. A person pastes the line into a console.

## A huddle with the published binary

`t17-sound-call` again, with the published Linux binary in place of the
build: it joins a huddle on the pinned relay through a PulseAudio in a
container ("you are in the call", then live). This shows the published
binary joins; it does not show the no-cookie case, because the harness's
home was not checked for a cookie. That case is `cookie.md`'s, with the test
binary built from the same commit.

## The site

Deployed after the release was published. getbzz.dev says
`everything in v0.17.1` and plays the v0.17 launch film; the film's three
files and `install.sh` are byte for byte the repository's; a headless
browser at 1280 and 390 wide found nothing overflowing. Not opened in a real
browser or on a phone.

## Not done

- A desktop session with a real sound card, and WSL: as `cookie.md` says.
- Apple Silicon and a person at a terminal program on macOS or Windows.
- The upgrade test was not run from v0.17.0: there is no migration and no
  change to what is stored.
