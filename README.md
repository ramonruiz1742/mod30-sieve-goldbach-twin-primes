# Deterministic Sieve Analysis and PLC Verification in $\mathbb{Z}/30\mathbb{Z}$

[![Goldbach DOI](https://img.shields.io/badge/Zenodo_Goldbach-10.5281%2Fzenodo.24023251-blue)](https://doi.org/10.5281/zenodo.24023251)
[![Twin Primes DOI](https://img.shields.io/badge/Zenodo_Twin_Primes-10.5281%2Fzenodo.24059902-blue)](https://doi.org/10.5281/zenodo.24059902)
[![PLC Data DOI](https://img.shields.io/badge/Zenodo_PLC_Data-10.5281%2Fzenodo.24050945-green)](https://doi.org/10.5281/zenodo.24050945)

**Author:** Ramón Ruiz (Independent Researcher, Barcelona, Spain)  
**Contact:** ramonruiz1742@gmail.com

---

## Overview

This repository provides reproducible computational verification scripts and empirical datasets accompanying three research papers on the deterministic modular structure of **Goldbach's Conjecture** and the **Twin Prime Conjecture** over coprime arithmetic progressions in $\mathbb{Z}/30\mathbb{Z}$ ($\varphi(30) = 8$).

Rather than relying on floating-point approximations or probabilistic primality tests, the theoretical balance identities are validated against **pure-integer deterministic sieve logs** executed on an industrial **Programmable Logic Controller (PLC)** up to $x = 10^9$.

### Published Preprints & Dataset (Zenodo)

1. **Goldbach's Conjecture (v8 — English & Spanish):**  
   *Deterministic Analysis of Goldbach's Conjecture via Modulo 30 Modular Arithmetic and Multiple Densities*  
   DOI: [https://doi.org/10.5281/zenodo.24023251](https://doi.org/10.5281/zenodo.24023251)

2. **Twin Prime Conjecture (v4 — English & Spanish):**  
   *Deterministic Analysis of the Twin Prime Conjecture via Modulo 30 Modular Arithmetic and Multiple Densities*  
   DOI: [https://doi.org/10.5281/zenodo.24059902](https://doi.org/10.5281/zenodo.24059902)

3. **PLC Experimental Data Compendium (English & Spanish):**  
   *Compendium of Experimental Data and Computational Comparisons for Goldbach's and the Twin Prime Conjectures Using a Programmable Logic Controller (PLC)*  
   DOI: [https://doi.org/10.5281/zenodo.24050945](https://doi.org/10.5281/zenodo.24050945)

---

## Core Mathematical Results

### 1. Exact Algebraic Balance Identities
For any coprime channel $(A, B)$ modulo 30, let $M_A$ denote the count of multiples (composites plus primes $\le \sqrt{x}$), $k_{ax} = M_A / T_A$ the natural multiple density, $k_{jx}$ the shifted-sieve multiple density over $\mathcal{U}_B$, and $k_{0x}$ the critical zero-overlap threshold. The exact partition counts for $p > \sqrt{x}$ satisfy:

$$P_P(x) = M_A (k_{jx} - k_{0x}) \quad \text{(Goldbach channel)}$$

$$P_G(x) = M_A (k_{jx} - k_{0x}) \quad \text{(Twin prime channel)}$$

with unconditional gap separation $k_{ax} - k_{0x} = \left(\frac{\pi_{(ax)}}{T_A}\right)\left(\frac{\pi_{(bx)}}{M_B}\right) > 0$.

### 2. Second-Order Sieve Constant & Hardy–Littlewood Convergence
Evaluating the second-order local survival factorization across primes $5 < p \le \sqrt{x}$ yields the convergent correction series:

$$C_0 = \sum_{p > 5} \frac{1}{(p - 1)^2} \approx 0.062565$$

* **Invariant Asymptotic Separation:** $k_{ax} - k_{jx}$ occupies $C_0 \approx 6.26\%$ of the available gap $k_{ax} - k_{0x}$, preserving a $1 - C_0 \approx 93.74\%$ survival margin above $k_{0x}$ and asymptotic dominance $(k_{ax} - k_{0x}) > 15(k_{ax} - k_{jx})$.
* **Per-Channel Scaling Factor:** $\dfrac{(1 - C_0) \cdot 3.75^2}{30} \approx 0.439423$.
* **Twin Primes (3 canonical channels in $\mathcal{R}_{30}^{\ast} = \{7, 11, 13, 17, 19, 23, 29, 31\}$):** $3 \times 0.439423 \approx 1.3183 \approx 2C_2$ (relative discrepancy: $-0.15\%$).
* **Goldbach Minimal Class ($N_{AB}(x) = 1.5$):** $1.5 \times 0.439423 \approx 0.6591 \approx C_2$ (relative discrepancy: $-0.15\%$).

---

## Quick Verification

To independently verify all theoretical constants, exact algebraic identities, and PLC experimental tables up to $x = 10^9$, run:

```bash
python verify_plc_identities.py
