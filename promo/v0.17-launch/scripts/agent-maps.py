#!/usr/bin/env python3
"""Rewrite the time maps of the agent shots (lines 6 and 7) in index.html from
the tapes' own marks, so a new take needs no hand-measured seconds, and the
film seconds of their key chips. A map is a list of [filmSecond, tapeSecond];
two entries at one film second are a cut inside the take. As v0.16's script,
with the v0.17 film times (line 6 at 21.35 s, line 7 at 25.55 s) and without
the apps shots."""
import json, pathlib, re
film = pathlib.Path(__file__).resolve().parent.parent
def marks(name):
    return {e["mark"]: e["t"] for e in map(json.loads, (film / "assets/tapes" / f"{name}.jsonl").read_text().splitlines()) if "mark" in e}
c, h = marks("mention"), marks("hands")
L6, L7, END = 21.35, 25.55, 28.85
maps = {
    # the picker, the message, a cut over the model's seconds, the reply count, the thread
    "s6": [[L6, c["send"] - 3.3], [L6 + 0.65, c["send"] - 2.1], [L6 + 1.55, c["send"] - 0.02], [L6 + 1.75, c["send"] + 0.23],
           [L6 + 1.75, c["answer:seen"] - 0.27], [L6 + 2.25, c["answer:seen"] + 0.23], [L6 + 2.25, c["thread:seen"] - 0.06],
           [L7, c["thread:seen"] + 1.9]],
    # the line at the top, Ctrl-Y, the command as the shell will get it, a, the reply count
    "s7": [[L7, h["ask:seen"] + 0.22], [L7 + 0.8, h["banner"] - 0.03], [L7 + 0.95, h["dialog-open:seen"] + 0.18],
           [L7 + 2.35, h["dialog"] - 0.02], [L7 + 2.6, h["allowed"] - 0.05], [END, h["answer:seen"] + 0.44]],
}
def film_at(m, tape):
    for (f0, t0), (f1, t1) in zip(m, m[1:]):
        if t0 <= tape <= t1 and t1 > t0:
            return f0 + (tape - t0) * (f1 - f0) / (t1 - t0)
keys = {"s7 Ctrl-Y": film_at(maps["s7"], h["banner"]), "s7 a": film_at(maps["s7"], h["dialog"])}
page = (film / "index.html").read_text()
for shot, points in maps.items():
    text = json.dumps([[round(x, 2), round(y, 2)] for x, y in points])
    page, n = re.subn(r'(mountTape\(\{ id: "%s", [^\n]*?map: )\[\[.*?\]\](, width)' % shot, lambda mo: mo.group(1) + text + mo.group(2), page)
    assert n == 1, shot
    print(shot, text)
chips = '["Ctrl-Y", %.2f, %.2f], ["a", %.2f, %.2f],' % (keys["s7 Ctrl-Y"], keys["s7 Ctrl-Y"] + 0.62, keys["s7 a"], keys["s7 a"] + 0.5)
page, n = re.subn(r'\[/\* @CHIPS67@ \*/[^\n]*', '[/* @CHIPS67@ */ ' + chips, page)
assert n == 1
(film / "index.html").write_text(page)
print("keys at film s:", {k: round(v, 2) for k, v in keys.items()})
print("cuts inside a take (tape seconds left out):", {
    "s6 the model's answer": round(c["answer:seen"] - 0.27 - (c["send"] + 0.23), 2),
    "s6 to the thread": round(c["thread:seen"] - 0.06 - (c["answer:seen"] + 0.23), 2),
    "s7 a to the reply count, played at": round((h["answer:seen"] + 0.44 - h["allowed"] + 0.05) / (END - L7 - 2.6), 2)})
