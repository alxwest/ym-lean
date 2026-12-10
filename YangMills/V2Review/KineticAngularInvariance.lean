import YangMills.V2Review.KineticJetScaleMoments
import YangMills.V2Review.KineticOPEBridge

set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option linter.unusedSimpArgs false
set_option linter.unnecessarySeqFocus false
noncomputable section
namespace YangMills.V2Review.KineticAngularInvariance
open MeasureTheory Set Perturbative KineticContactExtension KineticRadialMoments
open KineticJetScaleMoments
open scoped Topology

/-- Orthogonal maps in the actual four-coordinate space preserve its
Lebesgue measure. We use the canonical Euclidean norm conversion. -/
def euclideanEquiv : E4 ≃ₗ[ℝ] Spacetime :=
  (PiLp.continuousLinearEquiv 2 ℝ (fun _ : Fin 4 => ℝ)).toLinearEquiv

def liftIso (T : Spacetime ≃ₗ[ℝ] Spacetime)
    (hT : ∀ x, euclideanSquare (T x) = euclideanSquare x) : E4 ≃ₗᵢ[ℝ] E4 where
  toLinearEquiv := (euclideanEquiv.trans T).trans euclideanEquiv.symm
  norm_map' x := by
    apply (sq_le_sq₀ (norm_nonneg _) (norm_nonneg _)).mp |> fun h => le_antisymm (h ?_) ?_
    · rw [EuclideanSpace.real_norm_sq_eq, EuclideanSpace.real_norm_sq_eq]
      change euclideanSquare (T x.ofLp) ≤ euclideanSquare x.ofLp
      rw [hT]
    · apply (sq_le_sq₀ (norm_nonneg _) (norm_nonneg _)).mp
      rw [EuclideanSpace.real_norm_sq_eq, EuclideanSpace.real_norm_sq_eq]
      change euclideanSquare x.ofLp ≤ euclideanSquare (T x.ofLp)
      rw [hT]

theorem preserving (T : Spacetime ≃ₗ[ℝ] Spacetime)
    (hT : ∀ x, euclideanSquare (T x) = euclideanSquare x) :
    MeasurePreserving (T : Spacetime → Spacetime) volume volume := by
  have h := (PiLp.volume_preserving_ofLp (Fin 4)).comp
    ((liftIso T hT).measurePreserving.comp (PiLp.volume_preserving_toLp (Fin 4)))
  exact h

/-- Any genuine orthogonal change of coordinates leaves the radial
weighted moment unchanged, for real or complex integrands. -/
theorem annulus_invariant {F : Type*} [NormedAddCommGroup F] [NormedSpace ℝ F]
    (a b : ℝ) (T : Spacetime ≃ₗ[ℝ] Spacetime)
    (hT : ∀ x, euclideanSquare (T x) = euclideanSquare x) (P : Spacetime → F) :
    (∫ x in annulus a b, kernel x • P (T x)) =
      ∫ x in annulus a b, kernel x • P x := by
  let H := (annulus a b).indicator (fun x => kernel x • P x)
  have h := (preserving T hT).integral_comp
    T.toContinuousLinearEquiv.toHomeomorph.measurableEmbedding H
  have he : (fun x => H (T x)) =
      (annulus a b).indicator (fun x => kernel x • P (T x)) := by
    funext x
    have hmem : T x ∈ annulus a b ↔ x ∈ annulus a b := by simp [annulus,radialLength,hT]
    unfold H
    by_cases hx : x ∈ annulus a b
    · simp [hx,hmem.2 hx,kernel,hT]
    · simp [hx,show T x ∉ annulus a b from fun hh => hx (hmem.1 hh)]
  rw [he,integral_indicator (annulus_measurable a b)] at h
  unfold H at h
  rw [integral_indicator (annulus_measurable a b)] at h
  exact h

/-- Reflect one coordinate only. -/
def flip (i : Fin 4) : Spacetime ≃ₗ[ℝ] Spacetime :=
  LinearEquiv.piCongrRight (fun j : Fin 4 =>
    if j=i then LinearEquiv.neg ℝ else LinearEquiv.refl ℝ ℝ)

theorem flip_apply (i j : Fin 4) (x : Spacetime) :
    flip i x j = if j=i then -x j else x j := by
  unfold flip
  by_cases h : j=i <;> simp [h]

theorem flip_square (i : Fin 4) (x : Spacetime) :
    euclideanSquare (flip i x) = euclideanSquare x := by
  unfold euclideanSquare
  apply Finset.sum_congr rfl
  intro j _
  rw [flip_apply]
  split <;> ring

def permute (p : Equiv.Perm (Fin 4)) : Spacetime ≃ₗ[ℝ] Spacetime :=
  LinearEquiv.funCongrLeft ℝ ℝ p

theorem permute_apply (p : Equiv.Perm (Fin 4)) (x : Spacetime) (j : Fin 4) :
    permute p x j = x (p j) := rfl

theorem permute_square (p : Equiv.Perm (Fin 4)) (x : Spacetime) :
    euclideanSquare (permute p x) = euclideanSquare x := by
  unfold euclideanSquare
  simp_rw [permute_apply]
  exact Equiv.sum_comp p (fun j => x j ^ 2)

/-- The orthogonal 45-degree mixing of the first two coordinates,
as an involutive reflection with explicit inverse. -/
def mixMap : Spacetime →ₗ[ℝ] Spacetime where
  toFun x := fun i => if i=0 then (x 0+x 1)/Real.sqrt 2
    else if i=1 then (x 0-x 1)/Real.sqrt 2 else x i
  map_add' x y := by
    funext i
    change (if i=0 then (x 0+y 0+(x 1+y 1))/Real.sqrt 2
      else if i=1 then (x 0+y 0-(x 1+y 1))/Real.sqrt 2 else x i+y i) = _
    by_cases h0 : i=0 <;> by_cases h1 : i=1 <;> simp [h0,h1] <;> ring
  map_smul' c x := by
    funext i
    by_cases h0 : i=0 <;> by_cases h1 : i=1 <;> simp [h0,h1,smul_eq_mul] <;> ring

theorem mix_involutive : Function.Involutive mixMap := by
  intro x
  funext i
  have hs : Real.sqrt 2 ^ 2 = (2:ℝ) := Real.sq_sqrt (by norm_num)
  have hn : Real.sqrt 2 ≠ 0 := by positivity
  fin_cases i <;> simp [mixMap] <;> field_simp <;> rw [hs] <;> ring

def mix : Spacetime ≃ₗ[ℝ] Spacetime := LinearEquiv.ofInvolutive mixMap mix_involutive

theorem mix_apply (x : Spacetime) (i : Fin 4) :
    mix x i = if i=0 then (x 0+x 1)/Real.sqrt 2
      else if i=1 then (x 0-x 1)/Real.sqrt 2 else x i := rfl

theorem mix_square (x : Spacetime) : euclideanSquare (mix x) = euclideanSquare x := by
  have hs : Real.sqrt 2 ^ 2 = (2:ℝ) := Real.sq_sqrt (by norm_num)
  have hn : Real.sqrt 2 ≠ 0 := by positivity
  unfold euclideanSquare
  simp [Fin.sum_univ_succ,mix_apply]
  field_simp
  nlinarith [hs]

#print axioms preserving
#print axioms annulus_invariant
#print axioms flip_square
#print axioms permute_square
#print axioms mix_square

end YangMills.V2Review.KineticAngularInvariance
