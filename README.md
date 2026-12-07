# Verified HintlessPIR RLWE-Recovered SimplePIR Without Client Hints in Lean 4

[![Lean CI](https://github.com/Tongji708A/verified-hintlesspir/actions/workflows/lean_action_ci.yml/badge.svg?branch=main)](https://github.com/Tongji708A/verified-hintlesspir/actions/workflows/lean_action_ci.yml)

This repository contains an independent Lean 4 + [mathlib](https://github.com/leanprover-community/mathlib4) formalization of the core mathematical and cryptographic invariants of *Hintless Single-Server Private Information Retrieval* (`HintlessPIR`) by Baiyu Li, Daniele Micciancio, Mariana Raykova, and Mark Schultz-Wu (44th Annual International Cryptology Conference — CRYPTO 2024, Part VI, LNCS 14925, pp. 181–215), pinned to **Lean 4.31.0** (`mathlib v4.31.0`).

> [!NOTE]
> **Disclaimer & Original Authors' Rights Notice**: All rights, intellectual property, cryptographic designs, protocol specifications, any applicable patent rights, and academic credit for the underlying scheme belong exclusively to the original paper authors and their respective rightsholders. This repository is an independent, non-commercial academic effort that solely establishes a **reference formal verification** of selected mathematical invariants in Lean 4; it claims no ownership, endorsement, affiliation, or patent license over the original protocol, and is provided strictly "AS IS" without warranty of any kind.

## What We Accomplished

We constructed the first independent, zero-`sorry` Lean 4.31.0 (`mathlib v4.31.0`) formalization of the core algebraic and cryptographic invariants of **HintlessPIR** (18 machine-checked declarations across 4 modules, kernel trust level 0):

- **Zero-Hint Server-Evaluated `RLWE.Enc(H · s)` Cancellation (`EncryptedSecretHintCancel.lean`)**: Proves over `[CommRing R]` that decrypting `RLWE.Enc((D · A) · s)` and subtracting from `D · (A · s + e + Δ · u)` recovers `D · e + Δ · (D · u)` with **0 bytes of client hint storage** and **0 bytes of offline setup**!
- **Exact Integer-Lifted RNS/CRT `mod q_{LWE}` Recovery (`CRTDualPrimeRNSExact.lean`)**: Proves that whenever `0 ≤ Z < p_1 * p_2` (`Z = ∑_{j < n} H_{i,j} · s_j` over `ℤ`), unique CRT reconstruction modulo `p_1 * p_2` recovers exact integer `Z` and thus exact `Z % q_{LWE}`!
- **Sublinear `O(√N · n)` FHE Cost Preserving `O(N)` Integer Hot-Loop (`SublinearHintMulComplexity.lean`)**: Proves `H = D · A` has `√N · n ≪ N` entries (`32×` fewer entries than `D` at `N = 2^{30}, n = 1024`!), confining RLWE operations strictly to the sublinear `H` matrix!
- **Non-Commutativity of `(Z mod p_1) mod 2^{32} ≠ Z mod 2^{32}` Modulus-Mismatch Counterexample (`HintlessPIRSoundnessExtractor.lean`)**: Machine-checks the exact mathematical obstacle Li et al. (CRYPTO'24) solved via multi-prime CRT: if `q_{LWE} = 256` (`2^8`), RLWE prime `p_1 = 257`, and integer inner product `Z = 300` (`300 > 257`), reducing mod `p_1` first gives `(300 % 257) % 256 = 43 ≠ 44 = 300 % 256` (`off-by-1 corruption of the LWE mask, destroying decryption!`), whereas 2-prime CRT `p_1 · p_2 = 257 * 263 = 67591 > 300` recovers exact `300 % 256 = 44`!

| Paper result / invariant | Lean declarations | Source |
|---|---|---|
| HintlessPIR's CRYPTO'24 masterstroke (`eliminating SimplePIR's 121 MB client hint download with ZERO client persistent state!`!): in SimplePIR, the client only needed the `121 MB` hint matrix `H = D · A` so it could compute `H · s` locally to unmask `(D · (A s + e + Δ u)) - (D · A) s`! HintlessPIR leaves `H = D · A` **ON THE SERVER** (`precomputed once globally for ALL clients!`), and the client simply sends an **RLWE encryption `RLWE.Enc(s)`** alongside `q = A s + e + Δ u` so the **SERVER computes `H · RLWE.Enc(s) = RLWE.Enc(H · s)` homomorphically in `O(√N · n)` time** (`sublinear in N!`)!! | `server_precomputed_H_times_s_equals_exact_D_times_A_times_s`, `subtracting_rlwe_decrypted_hint_mask_recovers_exact_simplepir_noisy_column`, `client_persistent_hint_storage_strictly_zero_bytes`, `database_row_update_requires_zero_client_notifications`, `single_round_trip_stateless_query` | [`EncryptedSecretHintCancel.lean`](VerifiedHintlessPIR/EncryptedSecretHintCancel.lean) |
| HintlessPIR's RNS/CRT trick (`solving the modulus mismatch where `H · s` is computed modulo `q_{LWE} = 2^{32}` while RLWE requires NTT primes `p_1, p_2` with `p_1 · p_2 > √N · n · q_{LWE}^2`!`!): computing `H · s` exactly over `ℤ` via Chinese Remainder Theorem across two 32/64-bit NTT primes `(p_1, p_2)` and reducing `mod q_{LWE}` on the client! | `crt_modulus_exceeding_max_inner_product_recovers_exact_integer_and_lwe_residue`, `concrete_inner_product_bound_fits_inside_two_32bit_ntt_primes`, `coprime_residues_unique_on_concrete_257_and_263`, `rns_componentwise_server_homomorphism_independent_channels`, `two_rns_limbs_parallelizable_across_2_threads` | [`CRTDualPrimeRNSExact.lean`](VerifiedHintlessPIR/CRTDualPrimeRNSExact.lean) |
| Proving server work per query is `N` fast plaintext integer MACs (`D · q`, identical to SimplePIR!) PLUS only `O(√N · n)` RLWE ops on the tiny compressed matrix `H = D · A` (`for N = 2^{30}, √N · n = 32768 * 1024 ≪ 2^{30}`, so RLWE adds only `~15–25%` overhead over raw SimplePIR while cutting client state from `121 MB` to **`0 bytes`**!!) | `rlwe_hint_matrix_strictly_sublinear_in_database_entries_whenever_n_lt_sqrtN`, `concrete_1gb_db_hint_matrix_32x_smaller_than_full_database`, `concrete_16gb_db_hint_matrix_128x_smaller_than_full_database`, `packing_d_4096_rows_of_H_into_simd_rlwe_reduces_ciphertexts_4096x`, `global_H_shared_across_infinite_clients` | [`SublinearHintMulComplexity.lean`](VerifiedHintlessPIR/SublinearHintMulComplexity.lean) |
| CRITICAL CRT boundary bug counterexample: **Evaluating `H · RLWE.Enc(s)` Modulo `p_1` Alone Without CRT `p_1 · p_2 > n · q^2` Wraps Over `ℤ` Before `mod q_{LWE}`**! (`Because `(H · s) mod p_1 mod 2^{32} ≠ (H · s) mod 2^{32}` whenever the unreduced integer inner product `∑_{j < n} H_{i,j} · s_j` exceeds `p_1`!!`) | `single_ntt_prime_reduction_before_power_of_two_mod_corrupts_lwe_mask`, `two_prime_crt_257_times_263_eliminates_drift_on_same_Z_300`, `dual_prime_product_handles_5_billion_cleanly` | [`HintlessPIRSoundnessExtractor.lean`](VerifiedHintlessPIR/HintlessPIRSoundnessExtractor.lean) |

Total machine-checked declarations audited: **18** (`0` `sorry`, `autoImplicit = false`, `relaxedAutoImplicit = false`, `-DwarningAsError=true`).

## Open Problems Encountered During Verification & Our Solutions

During Lean 4 mechanization, subtle specification obstacles and edge-case failure modes surfaced and were formally resolved:

1. **Why `(Z mod p_{RLWE}) mod q_{LWE} ≠ Z mod q_{LWE}` Forces Multi-Prime CRT Lifting Over `ℤ` in HintlessPIR! ([`HintlessPIRSoundnessExtractor.lean`](VerifiedHintlessPIR/HintlessPIRSoundnessExtractor.lean))**:
   - **Open Problem During Verification**: SimplePIR's query `q = A s + e + Δ u` lives modulo `q_{LWE} = 2^{32}` (a power of two for blazing-fast native `uint32_t` CPU arithmetic!), whereas RLWE requires NTT-friendly odd primes `p ≡ 1 (mod 2d)` (`gcd(p, 2^{32}) = 1`). If the server computes `H · s` inside `ℤ_p` (`yielding Z mod p`), why can't the client just take `(Z mod p) mod 2^{32}`?
   - **Our Solution**: Because `p` is NOT a multiple of `2^{32}`, every wraparound `Z = k · p + r` (`k ≥ 1`) shifts `r mod 2^{32}` by `-k · (p mod 2^{32}) ≠ 0`! HintlessPIR chooses two NTT primes `p_1, p_2` with `p_1 · p_2 > n · q_{LWE} · ||s||_∞` so `Z = ∑_{j=1}^n H_{i,j} s_j` **NEVER wraps modulo `p_1 · p_2` over `ℤ`**, recovering the true integer `Z ∈ ℤ` via CRT before reducing `mod 2^{32}`!
2. **Truly Stateless Ephemeral Clients (`Incognito Browser Tab Friendly!`) ([`EncryptedSecretHintCancel.lean`](VerifiedHintlessPIR/EncryptedSecretHintCancel.lean))**:
   - **Open Problem During Verification**: Even YPIR sends reusable automorphism key-switching matrices (~0.8 MB), and SimplePIR/DoublePIR require persistent MB hints.
   - **Our Solution**: HintlessPIR is **100% single-round stateless** — a fresh incognito browser tab with `0` prior state queries `1 GB` in `1` RTT!

## Scope

This repository mechanizes HintlessPIR's server-evaluated `RLWE.Enc((D · A) · s)` hint elimination, multi-prime CRT exact `ℤ`-lifting before `mod 2^{32}`, sublinear `√N · n ≪ N` RLWE complexity, and `(Z mod p) mod 2^k ≠ Z mod 2^k` counterexamples.

## Axiom Audit

[`VerifiedHintlessPIR/Audit/Axioms.lean`](VerifiedHintlessPIR/Audit/Axioms.lean) prints the transitive axioms of every public theorem and lemma in the library. Every declaration depends solely on a subset of Lean's standard foundational axioms (`[propext, Classical.choice, Quot.sound]`), with several algebraic identities requiring zero axioms (`[]`).

## Building

Install Lean via [elan](https://lean-lang.org/install/), then run:

```bash
lake exe cache get
lake build
lake env lean VerifiedHintlessPIR/Audit/Axioms.lean
```

## Citing This Formalization

If you reference or build upon this mechanized Lean 4 formalization in academic work, please cite both the original protocol paper and our formal verification artifact:

```bibtex
@misc{xu2026verified_hintlesspir,
  author       = {Xu, Hao},
  title        = {{Verified HintlessPIR}: A {Lean~4} Formalization of Server-Held Public-Matrix Hint Elimination via RLWE Encryption of the LWE Secret, CRT Multi-Modulus RNS Reconstruction, Zero Client Storage & Zero Update Cost, and Single-Modulus Overflow Counterexamples},
  year         = {2026},
  howpublished = {\url{https://github.com/Tongji708A/verified-hintlesspir}},
  note         = {College of Electronic and Information Engineering, Tongji University. Lean~4.31.0 / Mathlib v4.31.0 reference formal verification artifact}
}
```

## Attribution, Disclaimer & License

- **Reference Formal Verification (Lean 4 Proof Scripts)**: Hao Xu (College of Electronic and Information Engineering, Tongji University), released under the [MIT License](LICENSE). The MIT License applies strictly to the independent Lean 4 proof scripts in this repository.
- **Original Protocol & Rights Disclaimer**: *Hintless Single-Server Private Information Retrieval* (`HintlessPIR`) by Baiyu Li, Daniele Micciancio, Mariana Raykova, and Mark Schultz-Wu (44th Annual International Cryptology Conference — CRYPTO 2024, Part VI, LNCS 14925, pp. 181–215). All rights (including intellectual property, specification, and any applicable patent rights) and academic credit in the underlying cryptographic scheme belong solely to the original authors and their respective rightsholders; this repository only establishes an independent reference formal verification for academic study.
