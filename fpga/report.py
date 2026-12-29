"""Prints resource use and timing from a nextpnr report."""
import json
import sys

d = json.load(open(sys.argv[1]))
for k in ("LUT4", "ALU", "DFF", "BSRAM", "MULT18X18"):
    u = d["utilization"][k]
    print(f"{k:10s} {u['used']:6d} / {u['available']}")
for f in d["fmax"].values():
    print(f"Fmax       {f['achieved']:6.1f} MHz (need {f['constraint']})")
