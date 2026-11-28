#!/usr/bin/env python3
"""analyse-played.py <played.f32> <sam voice.f32>: did Sam's generated voice
reach You's speaker? Compares the 10 ms loudness envelope of what You's null
sink played (scripts/test-audio-containers.sh record) with the envelope of
Sam's microphone loop (voice.py), at the lag that matches best. Prints the
seconds with sound, the best lag and the correlation; also the dominant pitch
(autocorrelation) in the played speech, against Sam's f0 (118 Hz) and You's
(196 Hz: You's own voice is never played back to You)."""
import sys
import numpy as np
SR = 48000
played = np.fromfile(sys.argv[1], "<f4"); voice = np.fromfile(sys.argv[2], "<f4")
def env(x):
    n = len(x) // 480; w = x[: n * 480].reshape(n, 480)
    return 20 * np.log10(np.sqrt((w ** 2).mean(1)) + 1e-9)
ep, ev = env(played), env(voice)
loud = ep > -45
print(f"played: {len(played)/SR:.1f} s, {loud.mean()*100:.0f} % of 10 ms windows above -45 dBFS ({loud.sum()/100:.1f} s)")
idx = np.where(loud)[0]
first, last = idx[0], idx[-1]
print(f"sound from {first/100:.1f} s to {last/100:.1f} s of the recording (the call); compared there only")
a = (ep[first:last + 1] > -45).astype(float); b = (ev > -45).astype(float)
reps = int(np.ceil(len(a) / len(b))) + 1
bb = np.tile(b, reps)
best = max(((np.corrcoef(a, bb[l:l + len(a)])[0, 1], l) for l in range(len(b))), key=lambda t: t[0])
print(f"best match with Sam's loop: correlation {best[0]:.2f} of the speech/silence pattern, loop offset {best[1]/100:.2f} s")
mask = np.zeros(len(played), bool); mask[: len(loud) * 480] = loud.repeat(480)
seg = played[mask]
def pitch(x):
    pitches = []
    for i in range(0, len(x) - 4800, 4800):
        f = x[i:i + 4800] - x[i:i + 4800].mean()
        if np.sqrt((f ** 2).mean()) < 0.01: continue
        c = np.correlate(f, f, "full")[len(f) - 1:]
        lo, hi = SR // 400, SR // 70
        pitches.append(SR / (lo + np.argmax(c[lo:hi])))
    return np.median(pitches) if pitches else float("nan")
print(f"median pitch of the played speech: {pitch(seg):.0f} Hz (Sam's source f0 118 Hz, You's 196 Hz)")
