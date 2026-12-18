module

import Targets
import Erdos738Bridge

-- Exact signature match against FormalConjectures/ErdosProblems/738.lean
example : ∀ {V : Type} (G : SimpleGraph V), G.chromaticNumber = ⊤ → G.CliqueFree 3 →
    ∀ {W : Type} [Fintype W] (T : SimpleGraph W), T.IsTree → T.IsIndContained G :=
  @Erdos738.erdos_738

example : ∀ {V : Type} (G : SimpleGraph V) (c : ℕ),
    (∀ S : Finset V, (G.induce (S : Set V)).Colorable c) → G.Colorable c :=
  @Erdos738.deBruijnErdos

#print axioms Erdos738.deBruijnErdos
#print axioms Erdos738.erdos_738
