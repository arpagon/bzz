# Model turns spent (openai-codex/gpt-6.1-sol, Pi Durable, the owner's Pi sign-in)

Bound (brief film17-B, 3): two turns in all, one for line 6, one for line 7, no retry.

| When (UTC, 2026-11-28) | Shot | Turn | Result |
|---|---|---|---|
| 13:55:29 | mention (line 6) | 1 of 2 | usable: the reply in the thread, "17 × 23 = 391." (3.8 s after Enter, tape 10.58 → 14.44) |
| 13:56:01 | hands (line 7) | 2 of 2 | usable: Scout asked to run `./test.sh` in `/mnt/site` (3.3 s after Enter), You allowed it with `a`, and the reply in the thread is "./test.sh passed: links, spelling, and build — all 3 checks OK." (1.8 s after `a`) |

`bzz agent show Scout` after the session (`run/agent-show-real.txt`): two turns, each
`answered · attempt 1`; one command asked and allowed. No other turn: the
warm-up only starts the agent's host.

Before them, the same session with the scripted stand-in (`MODE=rehearsal`,
no model): run 1 stopped itself (bzz drew nothing for 2.6 s while the
mention was typed, under a load average of 12 from other work on the
machine, so the check of the typed message failed: `logs/session-final-1.log`,
`run/attempt1/`); run 2, five minutes later, passed all 10 checks and the
scan, and the real session followed it at once (`logs/session-final-2.log`).

One expectation of the real take failed by wording only: `hands shown
+'3 checks passed'` is the stand-in's sentence; the model wrote "all 3 checks
OK". The claim of the line (the command's result in the thread) is on screen.
