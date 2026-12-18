/-
JSP-000606 / Erdős Problem #738 — de Bruijn–Erdős Compactness Bridge.

Attribution:
- Finite Gyárfás–Sumner conjecture (`GS.gyarfas_sumner`): Jędrzej Hodor,
  Freddie Illingworth, Piotr Micek, and Raphael Steiner
  (`RaphaelSteiner21/gyarfas-sumner` at commit
  `403d60e417e1c7c0c7c25b18bb2e7962ab4c2104`, Apache-2.0; Palomar Registry
  `PALOMAR-2026-12-16-000053`, v1).
- Bridge (`deBruijnErdos`, `erdos_738`): classical de Bruijn–Erdős
  compactness (1951) via Tychonoff's theorem, specialized to `k = 2`
  (triangle-free graphs). This repository does not claim authorship of
  `GS.gyarfas_sumner`.
-/
module

public import Targets
import Solution
import Mathlib.Topology.Compactness.Compact

@[expose] public section

namespace Erdos738

open SimpleGraph

/-- de Bruijn–Erdős compactness theorem (1951):
if every finite induced subgraph of `G` is `c`-colorable, then `G` is `c`-colorable. -/
theorem deBruijnErdos {V : Type} (G : SimpleGraph V) (c : ℕ)
    (hfin : ∀ S : Finset V, (G.induce (S : Set V)).Colorable c) :
    G.Colorable c := by
  classical
  rcases Nat.eq_zero_or_pos c with rfl | hc
  · have : IsEmpty V := ⟨fun v => by
      obtain ⟨col⟩ := hfin {v}
      exact Fin.elim0 (col ⟨v, Finset.mem_singleton_self v⟩)⟩
    exact Colorable.of_isEmpty 0
  · let : TopologicalSpace (Fin c) := ⊥
    have : DiscreteTopology (Fin c) := ⟨rfl⟩
    let E := {e : V × V // G.Adj e.1 e.2}
    let F : E → Set (V → Fin c) := fun e => {f | f e.1.1 ≠ f e.1.2}
    have hclosed : ∀ e : E, IsClosed (F e) := fun e => by
      change IsClosed ((fun f : V → Fin c => (f e.1.1, f e.1.2)) ⁻¹' {p | p.1 ≠ p.2})
      exact (isClosed_discrete _).preimage ((continuous_apply e.1.1).prodMk (continuous_apply e.1.2))
    have hcomp : IsCompact (Set.univ : Set (V → Fin c)) := isCompact_univ
    by_contra hnc
    have hdisj : Disjoint (Set.univ : Set (V → Fin c)) (⋂ e : E, F e) := by
      rw [Set.univ_disjoint]
      refine Set.eq_empty_iff_forall_notMem.mpr fun f hf => hnc ?_
      refine ⟨⟨f, fun {u v} huv => ?_⟩⟩
      exact Set.mem_iInter.mp hf ⟨(u, v), huv⟩
    obtain ⟨U, hU⟩ := (isCompact_iff_finite_subfamily_closed.mp hcomp) F hclosed hdisj
    let S : Finset V := U.image (fun e => e.1.1) ∪ U.image (fun e => e.1.2)
    obtain ⟨col⟩ := hfin S
    let f : V → Fin c := fun v =>
      if hv : v ∈ S then col ⟨v, hv⟩ else ⟨0, hc⟩
    have hf : f ∈ ⋂ e ∈ U, F e := by
      refine Set.mem_iInter₂.mpr fun e he => ?_
      have h1 : e.1.1 ∈ S := Finset.mem_union_left _ (Finset.mem_image_of_mem _ he)
      have h2 : e.1.2 ∈ S := Finset.mem_union_right _ (Finset.mem_image_of_mem _ he)
      change (if hv : e.1.1 ∈ S then col ⟨e.1.1, hv⟩ else ⟨0, hc⟩) ≠
             (if hv : e.1.2 ∈ S then col ⟨e.1.2, hv⟩ else ⟨0, hc⟩)
      simp only [h1, h2, dite_true]
      exact col.valid e.2
    exact Set.disjoint_left.mp hU (Set.mem_univ f) hf

/-- Erdős Problem #738 (JSP-000606), matching `FormalConjectures/ErdosProblems/738.lean`. -/
theorem erdos_738 : Target := by
  intro V G hχ htf W _ T ht
  by_contra hno
  obtain ⟨c, hc⟩ := GS.gyarfas_sumner T ht 2 (by omega)
  have hG : G.Colorable c := deBruijnErdos G c fun S => by
    let H := G.induce (S : Set V)
    have hclq : H.cliqueNum ≤ 2 := by
      by_contra hgt
      push Not at hgt
      obtain ⟨t, ht_clq⟩ := SimpleGraph.exists_isNClique_cliqueNum (G := H)
      obtain ⟨s, hs_sub, hs_card⟩ := Finset.exists_subset_card_eq (by rw [ht_clq.2]; omega : 3 ≤ t.card)
      have hs : G.IsNClique 3 (s.map ⟨Subtype.val, Subtype.val_injective⟩) := by
        refine ⟨?_, by simp [hs_card]⟩
        intro a ha b hb hab
        rcases Finset.mem_map.mp ha with ⟨a', ha', rfl⟩
        rcases Finset.mem_map.mp hb with ⟨b', hb', rfl⟩
        exact ht_clq.1 (hs_sub ha') (hs_sub hb') (fun h => hab (congrArg Subtype.val h))
      exact htf _ hs
    have hnoH : ¬ Nonempty (T ↪g H) := by
      rintro ⟨φ⟩
      let ι : H ↪g G := ⟨⟨Subtype.val, Subtype.val_injective⟩, Iff.rfl⟩
      exact hno ⟨ι.comp φ⟩
    exact hc H hclq hnoH
  have hle : G.chromaticNumber ≤ c := hG.chromaticNumber_le
  rw [hχ] at hle
  simp at hle

end Erdos738
