"""Test signals for the headphone jack.  Play the result with: afplay build/tone.wav

python host/make_if.py tone                 16 kHz sine
python host/make_if.py am                   1 kHz tone, AM on a 15 kHz carrier
python host/make_if.py am --audio song.wav  your own audio, AM on a 15 kHz carrier
"""
import argparse
from math import gcd
from pathlib import Path

import numpy as np
from scipy import signal
from scipy.io import wavfile

ap = argparse.ArgumentParser()
ap.add_argument("kind", choices=["tone", "am"])
ap.add_argument("--audio")
ap.add_argument("--seconds", type=float, default=20)
ap.add_argument("--out")
a = ap.parse_args()

FS = 48000
t = np.arange(int(a.seconds * FS)) / FS
if a.kind == "tone":
    x = np.sin(2 * np.pi * 16e3 * t)
else:
    m = np.sin(2 * np.pi * 1e3 * t)
    if a.audio:
        r, m = wavfile.read(a.audio)
        m = m.astype(float)
        if m.ndim > 1:
            m = m.mean(axis=1)
        g = gcd(r, FS)
        m = signal.resample_poly(m, FS // g, r // g)[: len(t)]
        m = signal.sosfiltfilt(signal.butter(6, 4000, fs=FS, output="sos"), m)
        m /= np.abs(m).max()
        t = t[: len(m)]
    x = (1 + 0.8 * m) / 1.8 * np.sin(2 * np.pi * 15e3 * t)

out = Path(a.out or f"build/{a.kind}.wav")
out.parent.mkdir(exist_ok=True)
wavfile.write(out, FS, np.repeat((0.9 * 32767 * x).astype(np.int16)[:, None], 2, axis=1))
print(f"wrote {out}")
