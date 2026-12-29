"""Record I/Q from the board:  python host/capture.py --seconds 5 --out build/capture.npz"""
import argparse
import glob
import time

import numpy as np
import serial

from frames import parse

ap = argparse.ArgumentParser()
ap.add_argument("--port", help="default: highest-numbered /dev/cu.usbserial-*")
ap.add_argument("--baud", type=int, default=1_000_000)
ap.add_argument("--seconds", type=float, default=5)
ap.add_argument("--out", default="build/capture.npz")
a = ap.parse_args()

port = a.port or max(glob.glob("/dev/cu.usbserial-*"), default=None)
if port is None:
    raise SystemExit("No /dev/cu.usbserial-* port found. Is the board plugged in with a data cable?")

raw = bytearray()
with serial.Serial(port, a.baud, timeout=0.1) as s:
    s.reset_input_buffer()
    end = time.time() + a.seconds
    while time.time() < end:
        raw += s.read(65536)

z, lost = parse(raw)
np.savez(a.out, z=z, fs=27e6 / 8 / 256)
print(f"{port}: {len(raw)} bytes, {len(z)} I/Q samples, {lost} frames lost, saved {a.out}")
