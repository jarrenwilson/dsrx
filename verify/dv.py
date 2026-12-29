"""Stimulus and checks for each block.  make test-<block> runs stim, the simulator, then check."""
import sys
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))
from model.gen_coeffs import fir_taps  # noqa: E402

B = ROOT / "build"
FCLK = 27e6
FS = FCLK / 8           # modulator rate, 3.375 MS/s
FS_OUT = FS / 64 / 4    # I/Q output rate, 13.18 kS/s
rng = np.random.default_rng(1)


def save(name, a):
    np.savetxt(B / name, np.asarray(a), fmt="%d")


def load(name, cols=1):
    p = B / name
    if not p.exists() or p.stat().st_size == 0:
        sys.exit(f"FAIL: simulation wrote no data to build/{name}. Is valid ever high?")
    try:
        a = np.loadtxt(p, ndmin=2)
    except ValueError:
        sys.exit(f"FAIL: build/{name} contains x or z values. Check your reset, and give RAM arrays an initial value.")
    return a[:, 0] if cols == 1 else a[:, :cols]


def need(ok, msg):
    print(("  ok    " if ok else "  FAIL  ") + msg)
    if not ok:
        sys.exit(1)


def db(x):
    return 10 * np.log10(np.maximum(x, 1e-30))


def dsm1(x):
    """Ideal first-order modulator, |x| < 1, returns 0/1 bits."""
    out, s = np.empty(len(x), int), 0.0
    for n, v in enumerate(x):
        y = 1.0 if s >= 0 else -1.0
        out[n] = y > 0
        s += v - y
    return out


def tone_snr(x, fs, f0, lo, hi, title, png, guard=6):
    """SNR of the strongest line near f0 against everything else in [lo, hi]."""
    n = len(x)
    w = np.blackman(n)
    x = x - (np.mean(x) if not np.iscomplexobj(x) else 0)
    p = np.abs(np.fft.fftshift(np.fft.fft(x * w))) ** 2
    f = np.fft.fftshift(np.fft.fftfreq(n, 1 / fs))
    near = np.where(np.abs(f - f0) < max(200, 8 * fs / n))[0]
    k = near[np.argmax(p[near])]
    sig = np.abs(np.arange(n) - k) <= guard
    band = (f >= lo) & (f <= hi)
    if not np.iscomplexobj(x):
        band &= f > 8 * fs / n
    snr = db(p[sig].sum()) - db(p[band & ~sig].sum())
    fig, ax = plt.subplots(figsize=(8, 3.6))
    sel = f > 0 if not np.iscomplexobj(x) else slice(None)
    ax.plot(f[sel] / 1e3, db(p / p[k])[sel], lw=0.6)
    if not np.iscomplexobj(x):
        ax.set_xscale("log")
    ax.set(xlabel="Frequency (kHz)", ylabel="dBc", ylim=(-140, 5), title=f"{title}: SNR {snr:.1f} dB")
    ax.grid(alpha=0.3)
    fig.tight_layout()
    fig.savefig(B / png, dpi=130)
    print(f"  plot  build/{png}")
    return snr, f[k]


# ---- nco -------------------------------------------------------------------
NCO_N, NCO_K = 65536, 1945


def stim_nco():
    save("nco_cfg.txt", [NCO_K * 65536, NCO_N])


def check_nco():
    a = load("nco_out.txt", 2)
    need(len(a) >= NCO_N, f"{len(a)} samples captured")
    z = a[:NCO_N, 0] + 1j * a[:NCO_N, 1]
    p = np.abs(np.fft.fft(z)) ** 2
    k = int(np.argmax(p))
    need(k == NCO_K, f"frequency lands in FFT bin {k} (want {NCO_K}); a mirrored bin means sin has the wrong sign")
    amp = np.sqrt(p[k]) / NCO_N
    need(abs(amp - 2047) < 3, f"amplitude {amp:.0f} (want about 2047)")
    p[k] = 0
    sfdr = db(amp**2 * NCO_N**2) - db(p.max())
    need(sfdr > 58, f"SFDR {sfdr:.1f} dBc (theory for 10 phase bits: 60 dBc)")


# ---- dsm_dac ---------------------------------------------------------------
DAC_N = 2**18


def stim_dsm_dac():
    f0 = 155 * FS / DAC_N
    save("dsm_dac_in.txt", np.round(0.7 * 2047 * np.sin(2 * np.pi * f0 * np.arange(DAC_N) / FS)))


def check_dsm_dac():
    y = load("dsm_dac_out.txt")
    need(set(np.unique(y)) <= {0, 1} and len(y) >= DAC_N - 4, "one output bit per strobe")
    snr, f = tone_snr(2 * y - 1, FS, 155 * FS / DAC_N, 0, 5e3, "dsm_dac", "dsm_dac.png")
    need(snr > 60, f"in-band SNR {snr:.1f} dB over 5 kHz, tone at {f:.0f} Hz")


# ---- mixer_1b --------------------------------------------------------------
def stim_mixer_1b():
    c = rng.integers(-2047, 2048, (2000, 2))
    save("mixer_1b_in.txt", np.c_[rng.integers(0, 2, 2000), c])


def check_mixer_1b():
    x = np.loadtxt(B / "mixer_1b_in.txt").astype(int)
    y = load("mixer_1b_out.txt", 2)
    s = 2 * x[:, 0] - 1
    want = np.c_[s * x[:, 1], -s * x[:, 2]]
    need(len(y) == len(want), f"{len(y)} outputs for {len(want)} inputs")
    need(np.array_equal(y, want), "I = +/-cos and Q = -/+sin, every sample exact")


# ---- cic_decim -------------------------------------------------------------
def box3(x, r=64):
    y = np.asarray(x, dtype=np.int64)
    for _ in range(3):
        c = np.cumsum(np.r_[np.zeros(r, np.int64), y])
        y = c[r:] - c[:-r]
    return y


def match(y, full, r, what):
    """Accept any pipeline latency or decimation phase, then demand exact equality."""
    y = y[4:]
    for k in range(0, 8 * r):
        ref = full[k::r][: len(y)]
        if len(ref) == len(y) and np.array_equal(ref, y):
            return need(True, f"{len(y)} {what} outputs bit-exact (alignment {k})")
    best = min(np.max(np.abs(full[k::r][: len(y)] - y)) for k in range(8 * r) if len(full[k::r]) >= len(y))
    need(False, f"{what} output is not bit-exact; closest alignment still differs by {best:.0f} LSB")


def stim_cic_decim():
    n = 64 * 200
    tone = 1500 * np.sin(2 * np.pi * 2e3 * np.arange(n) / FS)
    save("cic_decim_in.txt", np.r_[np.clip(np.round(tone + rng.normal(0, 200, n)), -2047, 2047), np.full(64 * 8, 2047)])


def check_cic_decim():
    x = np.loadtxt(B / "cic_decim_in.txt").astype(np.int64)
    y = load("cic_decim_out.txt")
    need(abs(len(y) - len(x) // 64) <= 1, f"{len(y)} outputs from {len(x)} inputs (decimate by 64)")
    need(y[-1] == (2047 * 64**3) >> 14, f"full-scale DC settles to {y[-1]:.0f} (want {(2047 * 64**3) >> 14}); "
                                         "a wrong value here means the registers are too narrow")
    match(y, box3(x) >> 14, 64, "CIC")


# ---- fir_decim -------------------------------------------------------------
def stim_fir_decim():
    x = np.round(np.clip(rng.normal(0, 9000, 4000), -32768, 32767))
    save("fir_decim_in.txt", np.r_[x, np.full(200, 32767)])


def check_fir_decim():
    x = np.loadtxt(B / "fir_decim_in.txt").astype(np.int64)
    y = load("fir_decim_out.txt")
    need(abs(len(y) - len(x) // 4) <= 1, f"{len(y)} outputs from {len(x)} inputs (decimate by 4)")
    match(y, np.clip(np.convolve(x, fir_taps()) >> 15, -32768, 32767)[: len(x)], 4, "FIR")


# ---- dsm_adc_if ------------------------------------------------------------
def stim_dsm_adc_if():
    pass


def check_dsm_adc_if():
    y = load("dsm_adc_if_out.txt")[-(2**17):]
    need(0.3 < y.mean() < 0.7, f"bit density {y.mean():.3f} with a mid-scale input")
    snr, f = tone_snr(2 * y - 1, FS, 2e3, 0, 5e3, "dsm_adc_if with RC model", "dsm_adc_if.png")
    need(snr > 45, f"in-band SNR {snr:.1f} dB over 5 kHz, tone at {f:.0f} Hz")


# ---- rx_chain --------------------------------------------------------------
IF, TONE = 15e3, 16e3


def rx_stim(bits):
    save("rx_chain_in.txt", bits)
    save("rx_chain_cfg.txt", [round(IF / FS * 2**32)])


def stim_rx_chain():
    n = 256 * 1200
    rx_stim(dsm1(0.7 * np.sin(2 * np.pi * TONE * np.arange(n) / FS)))


def check_iq(z, name, floor):
    z = z[40:]
    need(len(z) >= 250, f"{len(z)} I/Q samples after settling")
    snr, f = tone_snr(z, FS_OUT, TONE - IF, -4.5e3, 4.5e3, name, f"{name}.png")
    need(abs(f - 1e3) < 30, f"16 kHz input lands at {f:+.0f} Hz with a 15 kHz LO (want +1000)")
    need(snr > floor, f"SNR {snr:.1f} dB over +/-4.5 kHz")


def check_rx_chain():
    a = load("rx_chain_out.txt", 2)
    check_iq(a[:, 0] + 1j * a[:, 1], "rx_chain", 45)


def check_dsrx_top():
    from host.frames import parse
    z, lost = parse(load("dsrx_top_out.txt").astype(np.uint8).tobytes())
    need(lost == 0, f"{len(z)} frames parsed from the UART pin, {lost} lost")
    check_iq(z, "dsrx_top", 45)


# ---- spice: bits from ngspice through the same RTL --------------------------
def stim_spice():
    d = np.loadtxt(B / "afe.txt")
    t, v = d[:, 0], d[:, 1]
    k = np.arange(1, int(t[-1] * FS) - 1)
    rx_stim((v[np.searchsorted(t, (k + 0.5) / FS)] < 1.65).astype(int))


def check_spice():
    a = load("rx_chain_out.txt", 2)
    check_iq(a[:, 0] + 1j * a[:, 1], "spice_to_rtl", 35)


if __name__ == "__main__":
    B.mkdir(exist_ok=True)
    mode, block = sys.argv[1:3]
    fn = globals().get(f"{mode}_{block}")
    if fn:
        if mode == "check":
            print(f"check {block}")
        fn()
    if mode == "check":
        print(f"PASS  {block}")
