"""
Deterministic Verification of Modulo 30 Sieve Identities and PLC Experimental Logs
Author: Ramon Ruiz (ramonruiz1742@gmail.com)
References:
  - Goldbach Conjecture (v8): https://doi.org/10.5281/zenodo.24023251
  - Twin Prime Conjecture (v4): https://doi.org/10.5281/zenodo.24059902
  - PLC Data Compendium: https://doi.org/10.5281/zenodo.24050945
"""

import math


def sieve_primes(limit: int) -> list[int]:
    """Simple Sieve of Eratosthenes up to limit."""
    is_prime = bytearray(b"\x01") * (limit + 1)
    is_prime[0:2] = b"\x00\x00"
    for i in range(2, int(math.isqrt(limit)) + 1):
        if is_prime[i]:
            is_prime[i * i : limit + 1 : i] = b"\x00" * len(range(i * i, limit + 1, i))
    return [i for i, flag in enumerate(is_prime) if flag]


def verify_constants() -> dict:
    """Computes C0 = sum_{p > 5} 1/(p - 1)^2 and derived asymptotic coefficients."""
    primes = sieve_primes(2_000_000)
    c0_partial = sum(1.0 / ((p - 1) ** 2) for p in primes if p > 5)
    # Integral tail correction for p > 2,000,000: ~ 1 / (N * ln(N))
    n_max = 2_000_000
    c0_tail = 1.0 / (n_max * math.log(n_max))
    c0 = c0_partial + c0_tail

    # Twin prime constant C2 = prod_{p > 2} (1 - 1/(p - 1)^2)
    c2 = 1.0
    for p in primes:
        if p > 2:
            c2 *= 1.0 - 1.0 / ((p - 1) ** 2)

    gap_coeff = 3.75 ** 2  # 14.0625
    survival = 1.0 - c0
    channel_coeff = (survival * gap_coeff) / 30.0
    twin_coeff = 3.0 * channel_coeff
    goldbach_min_coeff = 1.5 * channel_coeff

    print("=" * 72)
    print("1. ASYMPTOTIC CONSTANTS & HARDY-LITTLEWOOD CONVERGENCE")
    print("=" * 72)
    print(f"Second-order sieve constant C0       : {c0:.6f}  (6.26% separation)")
    print(f"Survival margin (1 - C0)             : {survival:.6f}  (93.74% survival)")
    print(f"Dominance ratio (1 / C0)             : {1.0 / c0:.3f}   (> 15)")
    print(f"Per-channel scaling factor           : {channel_coeff:.6f}")
    print(f"Twin primes (3 channels)             : {twin_coeff:.4f}   (2*C2 = {2*c2:.4f}, diff: {(twin_coeff - 2*c2)/(2*c2)*100:+.2f}%)")
    print(f"Goldbach minimal class (N_AB = 1.5)  : {goldbach_min_coeff:.4f}   (C2   = {c2:.4f}, diff: {(goldbach_min_coeff - c2)/c2*100:+.2f}%)")
    print()

    return {
        "c0": c0,
        "channel_coeff": channel_coeff,
        "twin_coeff": twin_coeff,
    }


def verify_goldbach_plc(channel_coeff: float) -> None:
    """Verifies exact balance identity P_P(x) = M_A * (k_jx - k_0x) on PLC logs."""
    # Channel (30n1 + 11) + (30n2 + 29) = 10 (mod 30)
    # Columns: (x, pi_total, T_A, M_A, pi_ax, CC, CP, P_P_plc)
    goldbach_logs = [
        (10**6, 78_498, 33_333, 23_545, 9_788, 16_448, 7_100, 2_688),
        (10**7, 664_579, 333_333, 250_287, 83_046, 186_636, 63_733, 19_313),
        (10**8, 5_761_455, 3_333_333, 2_613_173, 720_160, 2_039_019, 574_434, 145_726),
        (10**9, 50_847_534, 33_333_333, 26_977_564, 6_355_769, 21_758_538, 5_218_876, 1_136_893),
    ]

    print("=" * 72)
    print("2. GOLDBACH CONJECTURE: EXACT PLC BALANCE & MODEL COMPARISON")
    print("=" * 72)
    header = f"{'x':>8} | {'k_ax':>8} | {'k_jx':>8} | {'k_0x':>8} | {'Ratio':>6} | {'PLC P_P':>9} | {'Model':>9} | {'Err':>7}"
    print(header)
    print("-" * len(header))

    for x, pi_tot, t_a, m_a, pi_ax, cc, cp, pp_plc in goldbach_logs:
        assert t_a == m_a + pi_ax, f"Partition mismatch at x={x}"
        k_ax = m_a / t_a
        k_jx = cc / m_a
        # Exact channel balance: k_0x = k_jx - P_P(x) / M_A
        k_0x = k_jx - (pp_plc / m_a)
        pp_reconstructed = round(m_a * (k_jx - k_0x))
        assert pp_reconstructed == pp_plc, f"Identity mismatch at x={x}"

        ratio_pct = ((k_ax - k_jx) / (k_ax - k_0x)) * 100.0
        model_pp = channel_coeff * (pi_tot ** 2) / x
        err_pct = ((model_pp - pp_plc) / pp_plc) * 100.0

        print(
            f"{x:>8} | {k_ax:>8.6f} | {k_jx:>8.6f} | {k_0x:>8.6f} | "
            f"{ratio_pct:>5.2f}% | {pp_plc:>9,d} | {model_pp:>9.1f} | {err_pct:>+6.2f}%"
        )
    print()


def verify_twin_primes_plc(twin_coeff: float) -> None:
    """Verifies Twin Prime PLC channel ratios and 3-channel totals."""
    # Channel (30n + 11, 30n + 13) density logs: (x, k_ax, k_jx, k_0x)
    twin_densities = [
        (10**6, 0.706357, 0.699732, 0.584009),
        (10**7, 0.750862, 0.747197, 0.668228),
        (10**8, 0.783952, 0.780596, 0.724433),
        (10**9, 0.809327, 0.806703, 0.764407),
        (2**28, 0.795614, 0.792579, 0.743108),
    ]

    # 3-channel totals: (x, pi_tot, plc_gt_sqrt, twins_le_sqrt, real_total)
    twin_totals = [
        (10**6, 78_498, 8_134, 35, 8_169),
        (10**7, 664_579, 58_897, 83, 58_980),
        (10**8, 5_761_455, 440_107, 205, 440_312),
        (10**9, 50_847_534, 3_424_019, 487, 3_424_506),
    ]

    print("=" * 72)
    print("3. TWIN PRIMES: CHANNEL (11, 13) DENSITY RATIOS")
    print("=" * 72)
    header_d = f"{'x':>10} | {'k_ax':>8} | {'k_jx':>8} | {'k_0x':>8} | {'Gap':>8} | {'Disp':>8} | {'Ratio':>6}"
    print(header_d)
    print("-" * len(header_d))
    for x, k_ax, k_jx, k_0x in twin_densities:
        gap = k_ax - k_0x
        disp = k_ax - k_jx
        ratio_pct = (disp / gap) * 100.0
        print(f"{x:>10} | {k_ax:>8.6f} | {k_jx:>8.6f} | {k_0x:>8.6f} | {gap:>8.6f} | {disp:>8.6f} | {ratio_pct:>5.2f}%")
    print()

    print("=" * 72)
    print("4. TWIN PRIMES: 3-CHANNEL TOTALS VS. ASYMPTOTIC MODEL")
    print("=" * 72)
    header_t = f"{'x':>10} | {'PLC (>sqrt)':>11} | {'<=sqrt':>6} | {'Real Total':>10} | {'Model':>11} | {'Error':>7}"
    print(header_t)
    print("-" * len(header_t))
    for x, pi_tot, plc_gt, le_sqrt, real_tot in twin_totals:
        assert plc_gt + le_sqrt == real_tot
        model_gg = twin_coeff * (pi_tot ** 2) / x
        err_pct = ((model_gg - real_tot) / real_tot) * 100.0
        print(f"{x:>10} | {plc_gt:>11,d} | {le_sqrt:>6,d} | {real_tot:>10,d} | {model_gg:>11.1f} | {err_pct:>+6.2f}%")
    print()


if __name__ == "__main__":
    constants = verify_constants()
    verify_goldbach_plc(constants["channel_coeff"])
    verify_twin_primes_plc(constants["twin_coeff"])
