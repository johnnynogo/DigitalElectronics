"""
Lab 6 - RC filter analysis for the PWM and PDM DACs.

Filter (from the lab sheet):  Vin --R1--+--R2--+-- Vout
                                       C1     C2
                                       |      |
                                      GND    GND

Nodal analysis (optionally with a load R_L, e.g. the scope's 1 MOhm, across C2):
    Y2 = s*C2 + 1/R_L
    V1 = V2 * (1 + R2*Y2)
    (Vin - V1)/R1 = s*C1*V1 + Y2*V2
 => H(s) = V2/Vin = 1 / [ (1 + s*R1*C1) * (1 + R2*Y2) + R1*Y2 ]
 With R_L -> infinity this is 1 / (s^2*R1*R2*C1*C2 + s*(R1*C1 + R2*C2 + R1*C2) + 1).

What the script does:
  1. Plots |H(f)| for C = 1 uF and C = 47 nF, with the PWM ripple
     frequencies (f0/256) and PDM tick frequencies (f0) marked.
  2. For step 6: builds the exact PWM and PDM bit streams for D = 20, 128, 160,
     pushes every harmonic through H, and reports the predicted average and
     peak-to-peak ripple at the filter output for all four f0.
  3. For step 7: gain of the filter at the sine frequency (timer / 20) for
     timer frequencies from 100 Hz to 1 kHz.

Usage:
    python3 rc_filter.py             # with the scope's 1 MOhm load
    python3 rc_filter.py --no-load   # ideal, unloaded filter
"""

import argparse

import numpy as np
import matplotlib.pyplot as plt

# ---------------------------------------------------------------- parameters
VDD = 3.3                          # GPIO high level [V]
N = 256                            # 8-bit DAC: ticks per PWM period
R1, R2 = 47e3, 68e3                # [Ohm]
CAPS = {"1 uF": 1e-6, "47 nF": 47e-9}
F0 = {"00": 400e3, "01": 200e3, "10": 100e3, "11": 50e3}
VALUES = [20, 128, 160]            # step 6
TIMER_FREQS = [100, 200, 300, 400, 500, 600, 700, 800, 900, 1000]  # step 7
SAMPLES_PER_SINE = 20


def H(f, C, r_load):
    """Complex transfer function of the two-stage RC filter at frequency f."""
    s = 2j * np.pi * np.asarray(f, dtype=float)
    y2 = s * C + (0.0 if r_load is None else 1.0 / r_load)
    return 1.0 / ((1 + s * R1 * C) * (1 + R2 * y2) + R1 * y2)


# ---------------------------------------------------------------- bit streams
def pwm_stream(d):
    """One PWM period: high while count < d."""
    return (np.arange(N) < d).astype(float)


def pdm_stream(d):
    """One full PDM period (256 ticks): carry out of an 8-bit accumulator."""
    acc, out = 0, np.empty(N)
    for n in range(N):
        acc += d
        out[n] = 1.0 if acc >= N else 0.0
        acc %= N
    return out


def filtered_output(bits, f0, C, r_load, n_harm=4 * N, pts=4096):
    """
    Steady-state filter output for a periodic bit stream.
    Each bit is held for one tick (1/f0), so the Fourier coefficients of the
    continuous waveform are the DFT of the bits times the zero-order-hold factor.
    Returns (average, peak-to-peak ripple) in volts.
    """
    k = np.arange(1, n_harm + 1)
    n = np.arange(N)
    dft = (VDD * bits) @ np.exp(-2j * np.pi * np.outer(n, k) / N)       # sum_n x[n] e^{-j2pi kn/N}
    zoh = (1 - np.exp(-2j * np.pi * k / N)) / (2j * np.pi * k / N)
    c_k = dft / N * zoh                                                 # Fourier coefficients
    f_k = k * f0 / N                                                    # harmonic frequencies
    y_k = c_k * H(f_k, C, r_load)

    c0 = VDD * bits.mean()
    avg = c0 * H(0.0, C, r_load).real
    t = np.linspace(0, N / f0, pts, endpoint=False)
    ripple = 2 * np.real(np.exp(2j * np.pi * np.outer(t, f_k)) @ y_k)
    return avg, ripple.max() - ripple.min()


def fmt_v(v):
    """Volts in a readable unit."""
    for unit, scale in (("V", 1), ("mV", 1e-3), ("uV", 1e-6), ("nV", 1e-9)):
        if abs(v) >= scale:
            return f"{v / scale:7.2f} {unit}"
    return f"{v:9.1e} V"


# ---------------------------------------------------------------- main
def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--no-load", action="store_true", help="ignore the scope's 1 MOhm input")
    args = parser.parse_args()
    r_load = None if args.no_load else 1e6
    load_txt = "unloaded" if r_load is None else "with 1 MOhm scope load"

    # 1) frequency response plot
    f = np.logspace(-1, 6, 2000)
    fig, ax = plt.subplots(figsize=(9, 5))
    for name, C in CAPS.items():
        ax.semilogx(f, 20 * np.log10(np.abs(H(f, C, r_load))), label=f"C = {name}")
    for sel, f0 in F0.items():
        ax.axvline(f0 / N, color="tab:red", ls=":", lw=0.8)
        ax.axvline(f0, color="tab:green", ls=":", lw=0.8)
    ax.plot([], [], color="tab:red", ls=":", label="PWM ripple, f0/256")
    ax.plot([], [], color="tab:green", ls=":", label="PDM tick rate, f0")
    ax.axvspan(100 / SAMPLES_PER_SINE, 1000 / SAMPLES_PER_SINE, color="0.85",
               label="sine, timer 100 Hz - 1 kHz")
    ax.set_xlabel("Frequency [Hz]")
    ax.set_ylabel("|H| [dB]")
    ax.set_ylim(-250, 5)
    ax.set_title(f"Two-stage RC filter, R1 = 47k, R2 = 68k ({load_txt})")
    ax.grid(True, which="both", lw=0.3)
    ax.legend(loc="lower left")
    fig.tight_layout()
    fig.savefig("rc_filter_response.png", dpi=150)
    print("Saved rc_filter_response.png\n")

    # 2) step 6 predictions
    for name, C in CAPS.items():
        print(f"=== Step 6 predictions, C = {name} ({load_txt}) ===")
        print(f"{'f0':>8} {'D':>4} {'average':>11} {'PWM ripple p-p':>16} {'PDM ripple p-p':>16}")
        for sel, f0 in F0.items():
            for d in VALUES:
                avg, rpp_pwm = filtered_output(pwm_stream(d), f0, C, r_load)
                _, rpp_pdm = filtered_output(pdm_stream(d), f0, C, r_load)
                print(f"{f0 / 1e3:6.0f}k {d:4d} {fmt_v(avg):>11} {fmt_v(rpp_pwm):>16} {fmt_v(rpp_pdm):>16}")
        print()

    # 3) step 7: filter gain at the sine frequency
    print(f"=== Step 7: filter gain at the sine frequency ({load_txt}) ===")
    print(f"{'timer':>7} {'sine':>7} " + " ".join(f"{'|H| ' + n:>11}" for n in CAPS))
    for ft in TIMER_FREQS:
        fs = ft / SAMPLES_PER_SINE
        gains = " ".join(f"{abs(H(fs, C, r_load)):11.3f}" for C in CAPS.values())
        print(f"{ft:5d}Hz {fs:5.0f}Hz {gains}")


if __name__ == "__main__":
    main()
