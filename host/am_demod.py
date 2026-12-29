"""AM audio from a capture:  python host/am_demod.py build/capture.npz && afplay build/capture.wav"""
import sys
from pathlib import Path

import numpy as np
from scipy import signal
from scipy.io import wavfile

src = Path(sys.argv[1])
d = np.load(src)
fs = float(d["fs"])
env = np.abs(d["z"])
env = signal.sosfiltfilt(signal.butter(2, 80, "highpass", fs=fs, output="sos"), env)
n = int(len(env) * 48000 / fs)
y = signal.resample(env, n)
wavfile.write(src.with_suffix(".wav"), 48000, (0.8 * 32767 * y / np.abs(y).max()).astype(np.int16))
print(f"wrote {src.with_suffix('.wav')} ({n / 48000:.1f} s)")
