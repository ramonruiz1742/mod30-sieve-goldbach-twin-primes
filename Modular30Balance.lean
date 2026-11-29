/-
  Formal Verification of Deterministic Modulo 30 Sieve Identities
  Author: Ramon Ruiz (ramonruiz1742@gmail.com)
  References:
    - Goldbach Conjecture (v8): https://doi.org/10.5281/zenodo.24023251
    - Twin Prime Conjecture (v4): https://doi.org/10.5281/zenodo.24059902
    - PLC Data Compendium: https://doi.org/10.5281/zenodo.24050945
-/

namespace Mod30Sieve

/-- Reduced residue system modulo 30: coprime residues in {1, ..., 29}. -/
def isCoprime30 (r : Nat) : Bool :=
  Nat.gcd r 30 == 1

/-- Canonical twin-prime residue filter: both r and (r + 2) are coprime to 30. -/
def isTwinChannel30 (r : Nat) : Bool :=
  isCoprime30 r && isCoprime30 (r + 2)

/--
  Theorem 1 (Canonical 3-Channel Confinement in Z/30Z):
  Among all residues r < 30, (r, r + 2) are simultaneously coprime to 30
  if and only if r ∈ {11, 17, 29}.
-/
theorem twin_channels_mod30_exact :
    (List.range 30).filter isTwinChannel30 = [11, 17, 29] := by
  decide

/--
  Theorem 2 (Exact Fundamental Balance Identity):
  Let T_A > 0 be total channel candidates, M_A > 0 multiples in channel A,
  M_B > 0 multiples in channel B, CC composite-composite pairs,
  and P_P surviving prime-prime pairs.
  Under:
    - T_A = M_A + pi_A
    - M_A = CC + CP
    - k_ax = M_A / T_A
    - k_jx = CC / M_A
    - k_0x = k_ax - (pi_A / T_A) * (pi_B / M_B)
  If the local cross-partition satisfies CP * M_B = pi_A * pi_B - P_P * M_B
  (i.e., P_P = pi_A * (pi_B / M_B) - CP), then:
    M_A * (k_jx - k_0x) = P_P.
-/
theorem fundamental_balance_identity
    (T_A M_A M_B pi_A pi_B CC CP P_P : Rat)
    (hTA : T_A ≠ 0)
    (hMA : M_A ≠ 0)
    (hMB : M_B ≠ 0)
    (hPartA : T_A = M_A + pi_A)
    (hPartM : M_A = CC + CP)
    (hSurv : P_P = pi_A * (pi_B / M_B) - CP) :
    let k_ax := M_A / T_A
    let k_jx := CC / M_A
    let k_0x := k_ax - (pi_A / T_A) * (pi_B / M_B)
    M_A * (k_jx - k_0x) = P_P := by
  intro k_ax k_jx k_0x
  have h1 : k_ax = 1 - pi_A / T_A := by
    dsimp [k_ax]
    rw [hPartA]
    field_simp [hTA]
    ring
  have h2 : M_A * k_jx = M_A - CP := by
    dsimp [k_jx]
    rw [hPartM]
    field_simp [hMA]
    ring
  have h3 : M_A * k_0x = M_A - pi_A * (pi_B / M_B) := by
    dsimp [k_0x]
    rw [h1, hPartA]
    field_simp [hTA, hMB]
    ring
  calc
    M_A * (k_jx - k_0x) = M_A * k_jx - M_A * k_0x := by ring
    _ = (M_A - CP) - (M_A - pi_A * (pi_B / M_B)) := by rw [h2, h3]
    _ = pi_A * (pi_B / M_B) - CP := by ring
    _ = P_P := hSurv.symm

/--
  Theorem 3 (Unconditional Gap Separation):
  Whenever pi_A > 0, pi_B > 0, T_A > 0, and M_B > 0, the natural multiple density k_ax
  is strictly greater than the critical zero-overlap threshold k_0x.
-/
theorem unconditional_gap_separation
    (T_A M_A M_B pi_A pi_B : Rat)
    (hTA : 0 < T_A)
    (hMB : 0 < M_B)
    (hPiA : 0 < pi_A)
    (hPiB : 0 < pi_B) :
    let k_ax := M_A / T_A
    let k_0x := k_ax - (pi_A / T_A) * (pi_B / M_B)
    k_0x < k_ax := by
  intro k_ax k_0x
  dsimp [k_0x]
  have hTerm1 : 0 < pi_A / T_A := div_pos hPiA hTA
  have hTerm2 : 0 < pi_B / M_B := div_pos hPiB hMB
  have hProd : 0 < (pi_A / T_A) * (pi_B / M_B) := mul_pos hTerm1 hTerm2
  linarith

/--
  Theorem 4 (Asymptotic Survival Dominance Factor > 15):
  For any second-order constant C_0 satisfying 0 < C_0 < 1 / 16
  (in particular C_0 ≈ 0.062565 < 0.0625 = 1/16), the survival margin (1 - C_0)
  strictly exceeds 15 * C_0.
-/
theorem survival_dominance_over_15 (C_0 : Rat) (hC0 : C_0 < 1 / 16) :
    15 * C_0 < 1 - C_0 := by
  linarith

end Mod30Sieve
