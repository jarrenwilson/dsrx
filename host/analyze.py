"""SNR and spectrum of a capture:  python host/analyze.py build/capture.npz --tone 1000"""
import argparse
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from verify.dv import tone_snr  # noqa: E402

ap = argparse.ArgumentParser()
ap.add_argument("file")
ap.add_argument("--tone", type=float, default=1000, help="expected baseband tone, Hz")
ap.add_argument("--bw", type=float, default=4500, help="one-sided bandwidth, Hz")
a = ap.parse_args()

d = np.load(a.file)
name = Path(a.file).stem
snr, f = tone_snr(d["z"], float(d["fs"]), a.tone, -a.bw, a.bw, name, f"{name}.png")
print(f"tone {f:+.1f} Hz   SNR {snr:.1f} dB   ENOB {(snr - 1.76) / 6.02:.1f} bits over +/-{a.bw:.0f} Hz")
