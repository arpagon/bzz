#!/usr/bin/env python3
"""voice.py <out.f32> <who>: a generated, voice-like microphone signal for
the huddle take, as raw 48 kHz mono float32 (what `pacat` plays into a null
sink whose monitor is the container's default microphone).

No words and no person: a glottal-like harmonic source (f0 with a slow
contour, declination and jitter) shaped by vowel formants that change at
syllable rate (about 4.5 a second), in phrases with pauses between them.
Each person has their own pitch and their own phrase times, so the lanes
show turns. The loop is LOOPS[who] seconds; the container plays it again and again.
Also writes <out>.json: the phrase times, so the take can be checked against
what arrived."""
import json, sys
import numpy as np

SR, LOOP = 48_000, 24.0
PEOPLE = {
    # who: (f0 Hz, phrases [start, end] in loop seconds, seed)
    "sam": (118.0, [[0.4, 2.7], [3.4, 5.8], [9.0, 11.3], [12.0, 13.6], [17.0, 19.6], [20.3, 22.2]], 7),
    "you": (196.0, [[0.3, 1.9], [4.6, 6.6]], 11),
}
# The loop's length per person: You speaks often enough that the join's
# microphone check (3 s) hears a voice whenever it runs.
LOOPS = {"sam": 24.0, "you": 8.0}
VOWELS = [(730, 1090, 2440), (270, 2290, 3010), (530, 1840, 2480), (570, 840, 2410),
          (300, 870, 2240), (660, 1720, 2410), (440, 1020, 2240), (490, 1350, 1690)]


def make(who: str) -> tuple[np.ndarray, list]:
    f0_base, phrases, seed = PEOPLE[who]
    rng = np.random.default_rng(seed)
    n = int(SR * LOOPS[who])
    t = np.arange(n) / SR
    env = np.zeros(n)
    formants = np.zeros((n, 3)) + np.array(VOWELS[0])
    f0 = np.full(n, f0_base)
    for start, end in phrases:
        # Declination over the phrase, a little rise at its start.
        a, b = int(start * SR), int(end * SR)
        span = np.linspace(0, 1, b - a)
        f0[a:b] = f0_base * (1.08 - 0.16 * span + 0.05 * np.sin(2 * np.pi * 1.3 * span * (end - start)))
        s = start
        while s < end - 0.1:
            d = rng.uniform(0.12, 0.30)
            gap = rng.uniform(0.02, 0.07)
            i, j = int(s * SR), int(min(s + d, end) * SR)
            m = j - i
            if m > 8:
                shape = np.sin(np.pi * np.linspace(0, 1, m)) ** 0.8 * rng.uniform(0.55, 1.0)
                env[i:j] = np.maximum(env[i:j], shape)
                v0, v1 = VOWELS[rng.integers(len(VOWELS))], VOWELS[rng.integers(len(VOWELS))]
                w = np.linspace(0, 1, m)[:, None]
                formants[i:j] = (1 - w) * np.array(v0) + w * np.array(v1)
            s += d + gap
    # Jitter: a slow random walk on f0.
    walk = np.cumsum(rng.normal(0, 1, n // 480 + 1))
    walk = np.repeat(walk - walk.mean(), 480)[:n] / (np.abs(walk).max() + 1e-9)
    f0 = f0 * (1 + 0.015 * walk)
    phase = 2 * np.pi * np.cumsum(f0) / SR
    out = np.zeros(n)
    bw = np.array([90.0, 110.0, 170.0])
    gains = np.array([1.0, 0.6, 0.3])
    for k in range(1, int(4200 / f0_base) + 1):
        fk = k * f0
        # Formant envelope at each harmonic: a sum of resonance peaks.
        amp = np.zeros(n)
        for q in range(3):
            amp += gains[q] / (1 + ((fk - formants[:, q]) / bw[q]) ** 2)
        amp *= 1.0 / k ** 0.6
        amp[fk > 7000] = 0
        out += amp * np.sin(k * phase)
    out *= env
    # A breath of noise at each syllable's start (consonants), quiet.
    onset = np.clip(np.diff(env, prepend=0) * 40, 0, 1)
    noise = rng.normal(0, 1, n)
    noise = np.convolve(noise, np.ones(4) / 4, mode="same") - np.convolve(noise, np.ones(24) / 24, mode="same")
    out += 0.08 * np.convolve(onset, np.ones(960) / 960, mode="same") * noise
    speech = env > 0.05
    rms = np.sqrt(np.mean(out[speech] ** 2))
    out *= 10 ** (-20 / 20) / rms          # -20 dBFS RMS while speaking
    # Room tone under everything, at -62 dBFS: a microphone is never digital
    # silence (bzz's gate stays shut below about -55 dBFS).
    out += 10 ** (-62 / 20) * rng.normal(0, 1, n)
    out = np.clip(out, -0.9, 0.9)
    # Fade the loop's ends so it joins without a click.
    fade = int(0.01 * SR)
    out[:fade] *= np.linspace(0, 1, fade); out[-fade:] *= np.linspace(1, 0, fade)
    return out.astype("<f4"), phrases


if __name__ == "__main__":
    path, who = sys.argv[1], sys.argv[2]
    signal, phrases = make(who)
    signal.tofile(path)
    meta = {"who": who, "sample_rate": SR, "loop_s": LOOPS[who], "f0_hz": PEOPLE[who][0], "phrases_s": phrases,
            "peak": float(np.abs(signal).max()), "speech_rms_dbfs": -20.0}
    with open(path + ".json", "w") as f:
        json.dump(meta, f, indent=1)
    print(json.dumps(meta))
