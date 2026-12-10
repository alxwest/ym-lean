import YangMills.V2Review.KineticAngularMoments

set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option linter.unusedSimpArgs false
set_option linter.unnecessarySeqFocus false
noncomputable section
namespace YangMills.V2Review.KineticAngularTensor
open MeasureTheory Set Perturbative KineticContactExtension KineticRadialMoments
open KineticAngularMoments KineticJetScaleMoments

/-- Three pairings of four slots, kept distinct even when all four
indices happen to agree. -/
def pairings (i j k l : Fin 4) : ℝ :=
  (if i=j ∧ k=l then 1 else 0) +
  (if i=k ∧ j=l then 1 else 0) +
  (if i=l ∧ j=k then 1 else 0)

theorem quart_pair_value (a b : ℝ) (ha : 0 < a) (i j : Fin 4) (hij : i ≠ j) :
    avg a b (quart i i j j) = moment 2 a b / 24 := by
  rw [quart_pair a b i j hij,quart_trace a b ha]
  ring

theorem quart_diag_value (a b : ℝ) (ha : 0 < a) (i : Fin 4) :
    avg a b (quart i i i i) = 3*(moment 2 a b / 24) := by
  rw [quart_diag,quart_ratio a b ha,quart_trace a b ha]
  ring

theorem quart_swap_middle (i j k l : Fin 4) :
    quart i j k l = quart i k j l := by
  funext x
  unfold quart
  ring

theorem quart_reverse_tail (i j k l : Fin 4) :
    quart i j k l = quart i l j k := by
  funext x
  unfold quart
  ring

theorem quart_move_third (i j k l : Fin 4) :
    quart i j k l = quart k i j l := by
  funext x
  unfold quart
  ring

theorem quart_move_fourth (i j k l : Fin 4) :
    quart i j k l = quart l i j k := by
  funext x
  unfold quart
  ring

theorem quart_move_second (i j k l : Fin 4) :
    quart i j k l = quart j i k l := by
  funext x
  unfold quart
  ring

/-- Complete four-index moment, including all unmatched and repeated
index cases. The tensor is the sum of the three Kronecker pairings. -/
theorem quart_formula (a b : ℝ) (ha : 0 < a) (i j k l : Fin 4) :
    avg a b (quart i j k l) = (moment 2 a b / 24) * pairings i j k l := by
  by_cases hij : i=j
  · subst j
    by_cases hkl : k=l
    · subst l
      by_cases hik : i=k
      · subst k
        rw [quart_diag_value a b ha]
        simp [pairings]
        ring
      · rw [quart_pair_value a b ha i k hik]
        simp [pairings,hik]
    · by_cases hik : i=k
      · subst k
        rw [quart_odd_three a b i l hkl]
        simp [pairings,hkl]
      · rw [quart_move_third i i k l,quart_odd_once a b k i i l hik hik (Ne.symm hkl)]
        simp [pairings,hkl,hik]
  · by_cases hik : i=k
    · subst k
      by_cases hjl : j=l
      · subst l
        rw [quart_swap_middle i j i j,quart_pair_value a b ha i j hij]
        simp [pairings,hij]
      · rw [quart_move_second i j i l,quart_odd_once a b j i i l hij hij (Ne.symm hjl)]
        simp [pairings,hij,hjl,Ne.symm hij]
    · by_cases hil : i=l
      · subst l
        by_cases hjk : j=k
        · subst k
          rw [quart_reverse_tail i j j i,quart_pair_value a b ha i j hij]
          simp [pairings,hij]
        · rw [quart_move_second i j k i,quart_odd_once a b j i k i hij (Ne.symm hjk) hij]
          simp [pairings,hij,hik,hjk]
      · rw [quart_odd_once a b i j k l (Ne.symm hij) (Ne.symm hik) (Ne.symm hil)]
        simp [pairings,hij,hik,hil]

#print axioms quart_pair_value
#print axioms quart_diag_value
#print axioms quart_formula

end YangMills.V2Review.KineticAngularTensor
