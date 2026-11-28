#!/usr/bin/env python3
"""Timelines of the final take of lines 6 and 7 (record-live.py form), story
order, one session, one Scout. Every step that waits for the agent waits on
what the screen shows, because in MODE=real a model answers:

  warmup     not for the film: the agent's host started and ready (no turn)
  mention    line 6: a mention, and the reply in the thread       (one turn)
  hands      line 7: the agent asks to run a command; Ctrl-Y; a   (one turn)
  palette-b  N1, another query (rehearsal only, no agent): Ctrl+K, "design"
             finds a channel, an action and a message search; Enter opens
             #design. Kept beside the approved palette take.

The same files serve the rehearsal (stand-in) and the real session."""
import json, os, pathlib
OUT = pathlib.Path(__file__).parent / "shots"; OUT.mkdir(exist_ok=True)
ESC, ENTER, TAB, CTRL_Y, CTRL_K = "\u001b", "\r", "\t", "\u0019", "\u000b"
def T(text, step=0.035): return {"type": text, "step": step}
def W(s): return {"wait": s}
def M(n): return {"mark": n}
def U(text, timeout=60, name=None, **kw):
    s = {"until": text, "timeout": timeout, **kw}
    if name: s["name"] = name
    return s
def open_team(settle=2.0):
    return [U("online", 60, "start"), W(1.2), T("  ", 0.15), W(0.4), T("team", 0.08), W(0.3), T(ENTER), W(settle)]
def say(text, mark="send"):
    return [M("compose"), T("i"), W(0.35), T("@Sco", 0.11), W(0.8), T(TAB), W(0.3), T(text, 0.028), W(0.5), M(mark), T(ENTER)]
def quit_(): return [W(0.8), T("q"), W(0.7), T("y"), W(1.5)]
shots = {
  "warmup": open_team() + [T(":agents" + ENTER, 0.03), U(["Scout · pi-durable · idle", "Scout · pi-durable · ready"], 300, "agent"), W(1.5), T(ESC), W(0.5)] + quit_(),
  "mention": open_team() + say("what is 17 times 23?") + [
      U("↳ 1 reply", 300, "answer"), W(1.0), T("G"), W(0.4), T(ENTER),
      U("context · 1 reply", 20, "thread", soft=True), W(4.0), M("shown"), T("q"), W(0.7)] + quit_(),
  "hands": open_team() + say("run ./test.sh in /mnt/site and tell me the result.") + [
      U("asks to run a command", 300, "ask"), W(2.5), M("banner"),
      T(CTRL_Y), U("a real command waits for your answer", 15, "dialog-open"), W(4.0), M("dialog"),
      T("a"), W(0.8), M("allowed"),
      U("↳ 1 reply", 300, "answer", count=2, soft=True), W(0.8), T("G"), W(0.4), T(ENTER),
      U("context · ", 20, "thread", soft=True), W(4.0), M("shown"), T("q"), W(0.7)] + quit_(),
  "palette-b": open_team() + [
      M("open"), T(CTRL_K), W(1.6), M("list"),
      T("design", 0.14), W(1.6), M("found"), T(ENTER),
      U("message #design", 10, "opened"), W(2.5), M("rest")] + quit_(),
}
for name, steps in shots.items():
    p = OUT / f"{name}.json"; p.write_text(json.dumps(steps, ensure_ascii=True) + "\n"); os.chmod(p, 0o600)
print(len(shots), "shots")
