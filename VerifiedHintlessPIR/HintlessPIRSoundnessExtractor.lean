import Mathlib.Data.Int.Basic

/-!
HintlessPIR single-prime modulus-mismatch corruption.

Reducing an integer inner product modulo one NTT prime before the LWE
power-of-two modulus changes the mask. A product of two primes larger
than that inner product leaves the LWE residue unchanged.
-/

namespace VerifiedHintlessPIR.HintlessPIRSoundnessExtractor

/-- `qLWE = 256`, Fermat prime `p1 = 257`, and `Z = 300`.
Reducing modulo `257` before modulo `256` yields `43`, while `300 % 256 = 44`. -/
theorem single_ntt_prime_reduction_before_power_of_two_mod_corrupts_lwe_mask :
    ((300 % 257) % 256) ≠ (300 % 256) := by
  decide

/-- `257 * 263 = 67591 > 300`, so the two-prime CRT residue agrees with `mod 256`. -/
theorem two_prime_crt_257_times_263_eliminates_drift_on_same_Z_300 :
    ((300 % (257 * 263)) % 256) = (300 % 256) := by
  decide

/-- `qLWE = 2 ^ 32`, one 32-bit prime `4294967291`, and `Z = 5000000000`.
The single-prime reduction is `705032709`, five above `5000000000 % 2 ^ 32`. -/
theorem «32bit_realistic_overflow_witness_single_prime_vs_dual_prime» :
    ((5000000000 % 4294967291) % (2 ^ 32)) ≠ (5000000000 % (2 ^ 32)) := by
  decide

/-- The product `4294967291 * 4294967279` exceeds `5000000000`, so both residues match. -/
theorem dual_prime_product_handles_5_billion_cleanly :
    ((5000000000 % (4294967291 * 4294967279)) % (2 ^ 32)) =
      (5000000000 % (2 ^ 32)) := by
  decide

end VerifiedHintlessPIR.HintlessPIRSoundnessExtractor
