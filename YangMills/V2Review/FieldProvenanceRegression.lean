import YangMills.V2Review.FieldProvenance
import Mathlib.Algebra.Polynomial.Eval.Defs
import Mathlib.Tactic

set_option autoImplicit false
set_option warningAsError true

/-! These are mathematical adversarial models, not native DF fields or
claims of Yang–Mills existence. The two mechanisms are actual distinct
polynomials or response functions, not invented provenance tags. -/

noncomputable section
namespace YangMills.V2Review.FieldProvenance.Regression
open Polynomial

/-- Different generating polynomials have exactly the same reading on each
of the two admissible histories. There is no choice of a source tag. -/
def binaryRead (p : ℝ[X]) (h : Bool) : ℝ :=
  p.eval (if h then 1 else 0)

theorem distinctGenerators : (X : ℝ[X]) ≠ X^2 := by
  intro e
  have h := congrArg (fun p : ℝ[X] => p.eval 2) e
  norm_num at h

theorem allReadsEqual : binaryRead X = binaryRead (X^2) := by
  funext h
  cases h <;> simp [binaryRead]

/-- All joint products with arbitrarily many other generators agree on
every admissible history, although the first generators are unequal. -/
theorem allJointProductsEqual (others : List (ℝ[X])) (h : Bool) :
    ((X :: others).map (fun p => binaryRead p h)).prod =
      (((X^2) :: others).map (fun p => binaryRead p h)).prod := by
  simp only [List.map_cons, List.prod_cons, congrFun allReadsEqual h]

theorem full_read_decoder_impossible :
    ¬ ∃ decode : (Bool → ℝ) → ℝ[X], ∀ p, decode (binaryRead p) = p :=
  no_source_decoder binaryRead distinctGenerators allReadsEqual

/-- Equal all-order single-field moments alone do not give the mixed
moment. The following law uses the same uniformly selected history for
every leg, rather than multiplying expectations or resampling. -/
def twoHistoryMoment (inputs : List (ℝ → ℝ)) : ℝ :=
  (((inputs.map fun f => f (-1)).prod) +
    ((inputs.map fun f => f 1).prod)) / 2

def firstResponse (x : ℝ) : ℝ := x
def oppositeResponse (x : ℝ) : ℝ := -x

theorem opposite_distinct : firstResponse ≠ oppositeResponse := by
  intro h
  have e := congrFun h 1
  norm_num [firstResponse, oppositeResponse] at e

theorem marginal_moments_equal (k : ℕ) :
    twoHistoryMoment (List.replicate k firstResponse) =
      twoHistoryMoment (List.replicate k oppositeResponse) := by
  simp [twoHistoryMoment, firstResponse, oppositeResponse, add_comm]

theorem same_history_mixed_differs :
    twoHistoryMoment [firstResponse, firstResponse] = 1 ∧
      twoHistoryMoment [firstResponse, oppositeResponse] = -1 := by
  norm_num [twoHistoryMoment, firstResponse, oppositeResponse]

end YangMills.V2Review.FieldProvenance.Regression
