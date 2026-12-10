import YangMills.PartialDiagonalContact
import YangMills.VacuumWordContinuation
import Mathlib.Analysis.Calculus.BumpFunction.FiniteDimension
import Mathlib.Analysis.Distribution.TemperedDistribution

set_option warningAsError true
set_option maxHeartbeats 900000
set_option backward.isDefEq.respectTransparency false
noncomputable section
namespace YangMills.V2Review.ContactTestSeparation

open Perturbative PerturbativeFlow
open scoped Topology
variable {G : CompactSimpleGaugeGroup}

theorem derivatives_support {n : ℕ} (j : Fin n) (legs : List (ExternalLeg G))
    (dirs : List (Fin 4)) (f : JointMomentumTest n legs) :
    tsupport (jointPositionDerivatives j legs dirs f) ⊆ tsupport f := by
  induction dirs with
  | nil => simp [jointPositionDerivatives]
  | cons mu rest ih =>
    let d : (Fin n → Spacetime) × (Fin legs.length → Spacetime) := (Pi.single j (Pi.single mu 1), 0)
    change tsupport (LineDeriv.lineDerivOpCLM (V := (Fin n → Spacetime) × (Fin legs.length → Spacetime)) ℂ
      (JointMomentumTest n legs) d (jointPositionDerivatives j legs rest f)) ⊆ tsupport f
    exact (SchwartzMap.tsupport_lineDerivOp_subset d (jointPositionDerivatives j legs rest f)).trans ih

/-- All normal derivative contact tests vanish on genuinely separated
insertion configurations. Spectator momenta and derivative order are arbitrary. -/
theorem pair_contact_off_diagonal {n : ℕ} (i j : Fin (n+2)) (h : i < j)
    (w : ContactDerivativeIndex) (legs : List (ExternalLeg G))
    (f : JointMomentumTest (n+2) legs) (hf : OffInsertionDiagonals f) :
    firstPairContactTest i j h w legs f = 0 := by
  ext xq
  let z := pairJointEmbedding i j legs xq
  -- The removed coordinate equals the retained contact coordinate.
  have heq : z.1 i = z.1 j := by
    change pairDiagonalPositions i j xq.1 i = pairDiagonalPositions i j xq.1 j
    unfold pairDiagonalPositions
    simp [h.ne]
  have hn : z ∉ tsupport f := fun hz => hf z hz i j h.ne heq
  have hn' : z ∉ tsupport (jointPositionDerivatives j legs (orderedMultiindex w) f) :=
    fun hz => hn (derivatives_support j legs _ f hz)
  change (pairDiagonalRestriction i j legs
    (jointPositionDerivatives j legs (orderedMultiindex w) f)) xq = 0
  rw [pairDiagonalRestriction, SchwartzMap.compCLM_apply]
  change (jointPositionDerivatives j legs (orderedMultiindex w) f) z = 0
  exact image_eq_zero_of_notMem_tsupport hn'



/-- A total diagonal contact in relative coordinates. It is a tempered
distribution before restricting to any separated test class. -/
def relativeDelta (n : ℕ) : OPE.MultiDistribution n :=
  { toFun := fun f => f 0
    map_add' := by intro f g; rfl
    map_smul' := by intro c f; rfl }

theorem relative_delta_local (n : ℕ) :
    OPE.IsLocalMultiDistribution (relativeDelta n) := by
  intro K _
  refine ⟨0, 1, by norm_num, ?_⟩
  intro f _
  simp only [relativeDelta, LinearMap.coe_mk, AddHom.coe_mk, Nat.zero_add,
    Finset.range_one, Finset.sum_singleton, one_mul]
  exact SchwartzMap.norm_le_seminorm ℂ f 0

theorem relative_delta_off_diagonal {n : ℕ} (hn : 0 < n)
    (f : OPE.RelativeTest n) (hf : OPE.MultiOffDiagonal f) :
    relativeDelta n f = 0 := by
  have h : (0 : OPE.RelativeSpace n) ∉ tsupport f := by
    intro hz
    exact (hf.2 0 hz).1 ⟨0,hn⟩ rfl
  change f 0 = 0
  exact image_eq_zero_of_notMem_tsupport h

/-- Exact scaling dimension 4n for a relative point delta. -/
theorem relative_delta_dilation {n : ℕ} (s : ℝ) (hs : s ≠ 0)
    (f : OPE.RelativeTest n) :
    relativeDelta n (OPE.dilateRelative s f) =
      ((s⁻¹ ^ (4*n) : ℝ) : ℂ) * relativeDelta n f := by
  change OPE.dilateRelative s f 0 = _
  rw [OPE.dilateRelative_apply hs, smul_zero]
  rfl

theorem relative_delta_nonzero (n : ℕ) : relativeDelta n ≠ 0 := by
  let bump : ContDiffBump (0 : OPE.RelativeSpace n) := ⟨1,2,by norm_num,by norm_num⟩
  let f : OPE.RelativeTest n :=
    (bump.hasCompactSupport.comp_left (by simp : (fun t : ℝ => (t:ℂ)) 0 = 0)).toSchwartzMap
      (Complex.ofRealCLM.contDiff.comp bump.contDiff)
  have hf : f 0 = 1 := by
    change (bump 0 : ℂ) = 1
    rw [bump.one_of_mem_closedBall (by simp; exact bump.rIn_pos.le)]
    norm_num
  intro h
  have hz := congrArg (fun T : OPE.MultiDistribution n => T f) h
  change f 0 = 0 at hz
  rw [hf] at hz
  exact one_ne_zero hz

/-- Adding a genuine diagonal distribution changes no separated
coefficient observation, even after every positive dilation. -/
theorem contact_addition_invisible {n : ℕ} (hn : 0 < n)
    (T : OPE.MultiDistribution n) (c : ℂ) (f : OPE.RelativeTest n)
    (hf : OPE.MultiOffDiagonal f) (s : ℝ) (hs : s ≠ 0) :
    (T + c • relativeDelta n) (OPE.dilateRelative s f) =
      T (OPE.dilateRelative s f) := by
  rw [LinearMap.add_apply, LinearMap.smul_apply, relative_delta_dilation s hs,
    relative_delta_off_diagonal hn f hf, mul_zero, smul_zero, add_zero]

theorem contact_addition_distinct {n : ℕ}
    (T : OPE.MultiDistribution n) (c : ℂ) (hc : c ≠ 0) :
    T + c • relativeDelta n ≠ T := by
  intro h
  have hz : c • relativeDelta n = 0 := add_right_inj T |>.mp (h.trans (add_zero T).symm)
  exact (smul_ne_zero hc (relative_delta_nonzero n)) hz

#print axioms derivatives_support
#print axioms pair_contact_off_diagonal
#print axioms relative_delta_local
#print axioms relative_delta_dilation
#print axioms relative_delta_nonzero
#print axioms contact_addition_invisible
#print axioms contact_addition_distinct

end YangMills.V2Review.ContactTestSeparation
