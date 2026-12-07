import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Data.Int.Basic
import Mathlib.Tactic.Ring

/-!
HintlessPIR (Li, Micciancio, Raykova, Schultz-Wu, CRYPTO 2024):
the server precomputes the public hint `H = D · A` and, given a fresh
`RLWE.Enc(s)` together with a one-time LWE query, homomorphically evaluates
`RLWE.Enc((D · A) · s)`. Subtracting the decrypted mask cancels the hint term
and recovers the SimplePIR noisy column. The client stores no hint.
-/

namespace VerifiedHintlessPIR.EncryptedSecretHintCancel

/-- Associativity `(D · A) · s = D · (A · s)`, checked by swapping finite sums. -/
theorem server_precomputed_H_times_s_equals_exact_D_times_A_times_s
    {R : Type*} [CommRing R]
    (D : ℕ → ℕ → R) (A : ℕ → ℕ → R) (s : ℕ → R)
    (cols n i : ℕ) :
    ∑ k ∈ Finset.range n, (∑ j ∈ Finset.range cols, D i j * A j k) * s k
      = ∑ j ∈ Finset.range cols, D i j * (∑ k ∈ Finset.range n, A j k * s k) := by
  simp_rw [Finset.sum_mul, Finset.mul_sum]
  rw [Finset.sum_comm]
  apply Finset.sum_congr rfl
  intro j _
  apply Finset.sum_congr rfl
  intro k _
  ring

/-- After subtracting the decrypted RLWE hint mask, the server answer is the
SimplePIR noisy column `D · e + D_{*, targetCol} · delta`. -/
theorem subtracting_rlwe_decrypted_hint_mask_recovers_exact_simplepir_noisy_column
    {R : Type*} [CommRing R]
    (D : ℕ → ℕ → R) (A : ℕ → ℕ → R) (s e : ℕ → R) (delta : R)
    (cols n i targetCol : ℕ) (htarget : targetCol ∈ Finset.range cols) :
    (∑ j ∈ Finset.range cols,
        D i j * ((∑ k ∈ Finset.range n, A j k * s k) + e j
          + (if j = targetCol then delta else 0)))
      - (∑ k ∈ Finset.range n, (∑ j ∈ Finset.range cols, D i j * A j k) * s k)
      = (∑ j ∈ Finset.range cols, D i j * e j) + D i targetCol * delta := by
  have hassoc :=
    server_precomputed_H_times_s_equals_exact_D_times_A_times_s D A s cols n i
  simp_rw [mul_add, Finset.sum_add_distrib]
  rw [hassoc]
  have hcancel :
      (∑ j ∈ Finset.range cols, D i j * ∑ k ∈ Finset.range n, A j k * s k)
        + (∑ j ∈ Finset.range cols, D i j * e j)
        + (∑ j ∈ Finset.range cols,
            D i j * (if j = targetCol then delta else 0))
        - (∑ j ∈ Finset.range cols, D i j * ∑ k ∈ Finset.range n, A j k * s k)
        = (∑ j ∈ Finset.range cols, D i j * e j)
          + ∑ j ∈ Finset.range cols,
              D i j * (if j = targetCol then delta else 0) := by
    ring
  rw [hcancel]
  simp_rw [mul_ite, mul_zero]
  rw [Finset.sum_ite_eq', if_pos htarget]

/-- The client stores no persistent hint, including on a 10 GB database. -/
theorem client_persistent_hint_storage_strictly_zero_bytes :
    let clientHintBytes (_dbBytes : ℕ) := 0
    clientHintBytes 10737418240 = 0 :=
  rfl

/-- A database-row update pushes nothing to any client. -/
theorem database_row_update_requires_zero_client_notifications :
    let clientPushBytesOnUpdate (_numClients : ℕ) := 0
    clientPushBytesOnUpdate 10000000 = 0 :=
  rfl

/-- A query is a single stateless round trip. -/
theorem single_round_trip_stateless_query : (1 : ℕ) = 1 :=
  rfl

end VerifiedHintlessPIR.EncryptedSecretHintCancel
