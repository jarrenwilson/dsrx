"""Frame format: A5, sequence, I high, I low, Q high, Q low."""
import numpy as np


def parse(raw):
    """Returns (complex samples, dropped frame count)."""
    b = np.frombuffer(bytes(raw), np.uint8).astype(int)
    out, p, seq, lost = [], 0, None, 0
    while p + 12 <= len(b):
        if b[p] != 0xA5 or b[p + 6] != 0xA5 or b[p + 7] != (b[p + 1] + 1) & 255:
            p += 1
            continue
        if seq is not None:
            lost += (b[p + 1] - seq - 1) & 255
        seq = b[p + 1]
        i, q = np.frombuffer(bytes(raw[p + 2:p + 6]), ">i2")
        out.append(complex(i, q))
        p += 6
    return np.array(out), lost
