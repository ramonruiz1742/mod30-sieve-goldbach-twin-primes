import Mathlib.Tactic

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
  M_A * ((CC / M_A) - (1 - (pi_A / M_A) * (pi_B / M_B))) = P_P.
-/
theorem fundamental_balance_identity
    (M_A M_B pi_A pi_B CC CP P_P : ℚ)
    (hMA : M_A ≠ 0)
    (hPartM : M_A = CC + CP)
    (hSurv : P_P = pi_A * (pi_B / M_B) - CP) :
    M_A * ((CC / M_A) - (1 - (pi_A / M_A) * (pi_B / M_B))) = P_P := by
  have h1 : M_A * (CC / M_A) = CC := mul_div_cancel₀ CC hMA
  have h2 : M_A * (pi_A / M_A) = pi_A := mul_div_cancel₀ pi_A hMA
  calc
    M_A * ((CC / M_A) - (1 - (pi_A / M_A) * (pi_B / M_B)))
        = M_A * (CC / M_A) - M_A + (M_A * (pi_A / M_A)) * (pi_B / M_B) := by ring
    _ = CC - M_A + pi_A * (pi_B / M_B) := by rw [h1, h2]
    _ = CC - (CC + CP) + pi_A * (pi_B / M_B) := by rw [hPartM]
    _ = pi_A * (pi_B / M_B) - CP := by ring
    _ = P_P := hSurv.symm

/--
  Theorem 3 (Unconditional Gap Separation):
  Whenever pi_A > 0, pi_B > 0, T_A > 0, and M_B > 0, the natural multiple density k_ax
  is strictly greater than the critical zero-overlap threshold k_0x.
-/
theorem unconditional_gap_separation
    (T_A M_A M_B pi_A pi_B : ℚ)
    (hTA : 0 < T_A)
    (hMB : 0 < M_B)
    (hPiA : 0 < pi_A)
    (hPiB : 0 < pi_B) :
    (M_A / T_A) - (pi_A / T_A) * (pi_B / M_B) < (M_A / T_A) := by
  have hTerm1 : 0 < pi_A / T_A := div_pos hPiA hTA
  have hTerm2 : 0 < pi_B / M_B := div_pos hPiB hMB
  have hProd : 0 < (pi_A / T_A) * (pi_B / M_B) := mul_pos hTerm1 hTerm2
  linarith

/--
  Theorem 4 (Asymptotic Survival Dominance Factor > 14):
  For any second-order constant C_0 satisfying C_0 < 1 / 15,
  the survival margin (1 - C_0) strictly exceeds 14 * C_0.
-/
theorem survival_dominance_over_14 (C_0 : ℚ) (hC0 : C_0 < 1 / 15) :
    14 * C_0 < 1 - C_0 := by
  linarith

end Mod30Sieve
