#!/usr/bin/env python3
"""Write the timelines of the v0.17 film's new model-free shots:
  kit/shots/palette.json   (the kit's record-tape format; shoot.sh records it)
  shots/huddle2.json       (record-multi.py: You and Sam, a real call)
Both mode 0600."""
import json, os, pathlib
HERE = pathlib.Path(__file__).parent
ESC, ENTER, CTRL_K, BS = "\u001b", "\r", "\u000b", "\u007f"
def T(text, step=0.06, pane=None):
    s = {"type": text, "step": step}
    if pane: s["pane"] = pane
    return s
def W(s): return {"wait": s}
def M(n): return {"mark": n}
def U(pane, text, timeout=30, name=None, **kw):
    s = {"pane": pane, "until": text, "timeout": timeout, **kw}
    if name: s["name"] = name
    return s
def write(path, data):
    path.parent.mkdir(exist_ok=True)
    path.write_text(json.dumps(data, ensure_ascii=True) + "\n"); os.chmod(path, 0o600)

# Palette: Ctrl+K over #team; "des" finds #design, Enter opens it; Ctrl+K again,
# "hud" finds the huddle's actions with their keys and commands; Esc; Ctrl+K,
# "the" (themes, and the search row); Esc.
palette = [W(1.5), T("  ", 0.15), W(0.4), T("team", 0.08), W(0.3), T(ENTER, 0.1), W(2.0),
           M("open"), T(CTRL_K), W(1.6), M("list"),
           T("des", 0.18), W(1.4), M("found"), T(ENTER), W(2.0), M("opened"),
           T(CTRL_K), W(1.0), M("hud"), T("hud", 0.18), W(2.0), M("hud-shown"), T(ESC), W(0.8),
           T(CTRL_K), W(0.8), M("theme"), T("theme", 0.15), W(2.0), M("theme-shown"), T(ESC), W(1.0)]
write(HERE / "kit" / "shots" / "palette.json", palette)

def open_team(p):
    return [T("  ", 0.15, p), W(0.4), T("team", 0.08, p), W(0.3), T(ENTER, 0.1, p)]
steps = [U("you", "online", 60, "start-you"), U("sam", "online", 60, "start-sam"), W(1.0)]
steps += open_team("sam") + open_team("you") + [W(2.0)]
# Sam starts the huddle in #team and unmutes.
steps += [M("sam-start"), T(":huddle start", 0.05, "sam"), T(ENTER, 0.1, "sam"),
          U("sam", "y start", 10, "sam-confirm"), W(1.0), T("y", 0.1, "sam"),
          U("sam", "joined the huddle", 20, "sam-joined"), W(1.0), T("m", 0.1, "sam"), W(3.0)]
# You join: the confirmation with the microphone check, y, the lanes; then m.
steps += [M("join"), T(":huddle join", 0.07, "you"), W(0.3), T(ENTER, 0.1, "you"),
          U("you", "y join", 10, "confirm"), W(3.0), M("check"),
          T("y", 0.1, "you"), U("you", "joined the huddle", 20, "joined"), W(5.0), M("lanes"),
          M("unmute"), T("m", 0.1, "you"), W(6.0), M("live"), W(6.0), M("end")]
write(HERE / "shots" / "huddle2.json", {
    "panes": {w: {"cols": 120, "rows": 32, "cellWidth": 12, "cellHeight": 26,
                  "command": [str(HERE / "bzz-as.sh"), w]} for w in ("you", "sam")},
    "startAfter": 2.0, "tail": 2.0, "steps": steps})
print("palette:", len(palette), "steps; huddle2:", len(steps), "steps")
