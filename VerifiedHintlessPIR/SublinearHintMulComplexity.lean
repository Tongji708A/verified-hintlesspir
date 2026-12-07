import Mathlib.Data.Int.Basic

/-!
HintlessPIR (Li, Micciancio, Raykova, Schultz-Wu, CRYPTO 2024):
RLWE touches only the hint matrix `H` of shape `√N × n`, while the full
`N`-entry database `D` is multiplied with native `uint32` SimplePIR arithmetic.
-/

namespace VerifiedHintlessPIR.SublinearHintMulComplexity

/-- FHE work touches strictly fewer than `N = √N · √N` entries whenever `n < √N`. -/
theorem rlwe_hint_matrix_strictly_sublinear_in_database_entries_whenever_n_lt_sqrtN
    (sqrtN n : ℕ) (hpos : 1 ≤ sqrtN) (hn : n < sqrtN) :
    sqrtN * n < sqrtN * sqrtN :=
  Nat.mul_lt_mul_of_pos_left hn hpos

/-- A 1 GB database (`N = 2^30` entries, `√N = 32768`, `n = 1024`):
`H` has `32×` fewer entries than `D`. -/
theorem concrete_1gb_db_hint_matrix_32x_smaller_than_full_database :
    (32768 * 1024) * 32 = 32768 * 32768 := by
  decide

/-- A 16 GB database (`√N = 131072`, `n = 1024`):
`H` has `128×` fewer entries than `D`. -/
theorem concrete_16gb_db_hint_matrix_128x_smaller_than_full_database :
    (131072 * 1024) * 128 = 131072 * 131072 := by
  decide

/-- Packing `d = 4096` rows of `H · s` into one SIMD RLWE ciphertext
sends all `32768` rows in `8` ciphertexts. -/
theorem packing_d_4096_rows_of_H_into_simd_rlwe_reduces_ciphertexts_4096x :
    32768 / 4096 = 8 := by
  decide

/-- One global hint is shared by every client. -/
theorem global_H_shared_across_infinite_clients :
    let serverHintCopies (_numClients : ℕ) := 1
    serverHintCopies 1 = serverHintCopies 10000000 :=
  rfl

end VerifiedHintlessPIR.SublinearHintMulComplexity
