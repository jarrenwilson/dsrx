"""Writes the two ROM files the RTL loads: rtl/sine1024.hex and rtl/fir64.hex."""
from pathlib import Path
import numpy as np
from scipy import signal

RTL = Path(__file__).resolve().parents[1] / "rtl"
FS_CIC = 27e6 / 8 / 64      # CIC output rate, 52.73 kS/s
PASS, STOP = 4.5e3, 8.6e3   # channel edges in Hz


def sine_rom(n=1024, bits=12):
    amp = 2 ** (bits - 1) - 1
    return np.round(amp * np.sin(2 * np.pi * np.arange(n) / n)).astype(int)


def fir_taps(taps=63, r=64, order=3):
    """Low-pass with inverse CIC droop, 63 symmetric taps padded to 64, sum = 32768."""
    f = np.linspace(100, PASS, 12)
    droop = np.abs(np.sin(np.pi * f / FS_CIC) / (r * np.sin(np.pi * f / FS_CIC / r))) ** order
    bands = np.r_[np.repeat(f, 2)[1:-1], STOP, FS_CIC / 2]
    want = np.r_[np.repeat(1 / droop, 2)[1:-1], 0, 0]
    h = signal.firls(taps, bands, want, weight=np.r_[np.ones(11), 5], fs=FS_CIC)
    q = np.round(h / h.sum() * 32768).astype(int)
    q[taps // 2] += 32768 - q.sum()
    return np.r_[q, 0]


def write_hex(path, vals, bits):
    path.write_text("".join(f"{v & (2**bits - 1):0{(bits + 3) // 4}x}\n" for v in map(int, vals)))


if __name__ == "__main__":
    write_hex(RTL / "sine1024.hex", sine_rom(), 12)
    write_hex(RTL / "fir64.hex", fir_taps(), 16)
    print("wrote rtl/sine1024.hex and rtl/fir64.hex")
