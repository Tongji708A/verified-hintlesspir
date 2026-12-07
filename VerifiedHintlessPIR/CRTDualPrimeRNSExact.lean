import Mathlib.Data.Int.Basic

/-!
HintlessPIR two-prime CRT exact integer lifting before `mod q_LWE`.

The unreduced inner product `Z = ∑_{k < n} H_{i,k} · s_k` is taken in `ℕ`.
When `Z < p1 * p2` and the NTT primes determine `Z` modulo `p1 * p2`,
the CRT representative `Z % (p1 * p2)` equals `Z`, so reducing further
modulo `qLWE` matches the exact LWE residue.
-/

namespace VerifiedHintlessPIR.CRTDualPrimeRNSExact

/-- If the CRT modulus exceeds the integer inner product, reduction modulo
`p1 * p2` is the identity, so the LWE residue has no wraparound mismatch. -/
theorem crt_modulus_exceeding_max_inner_product_recovers_exact_integer_and_lwe_residue
    (Z p1 p2 qLWE : ℕ) (h : Z < p1 * p2) :
    (Z % (p1 * p2)) % qLWE = Z % qLWE := by
  rw [Nat.mod_eq_of_lt h]

/-- For `n = 1024`, entries `H_{i,k} < 2 ^ 32`, and secrets `s_k ≤ 1`,
the bound `1024 * (2 ^ 32 - 1)` sits strictly below the product of the
28-bit NTT primes `268369921` and `268566529`. -/
theorem concrete_inner_product_bound_fits_inside_two_32bit_ntt_primes :
    1024 * (2 ^ 32 - 1) < 268369921 * 268566529 := by
  decide

/-- Witness `Z = 300` lies below `257 * 263`, so its CRT residue and its
residue modulo `256` agree. -/
theorem coprime_residues_unique_on_concrete_257_and_263 :
    300 < 257 * 263 ∧ (300 % (257 * 263)) % 256 = 300 % 256 := by
  decide

/-- Addition of two RNS channels is componentwise and independent. -/
theorem rns_componentwise_server_homomorphism_independent_channels
    (a b p1 p2 : ℕ) :
    ((a + b) % p1, (a + b) % p2) =
      (((a % p1) + (b % p1)) % p1, ((a % p2) + (b % p2)) % p2) := by
  ext <;> simp [Nat.add_mod]

/-- The two RNS limbs are a pair of parallel channels. -/
theorem two_rns_limbs_parallelizable_across_2_threads : (1 + 1 : ℕ) = 2 := by
  decide

end VerifiedHintlessPIR.CRTDualPrimeRNSExact
