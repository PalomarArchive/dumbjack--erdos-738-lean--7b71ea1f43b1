/-
JSP-000606 / Erdős Problem #738 — Root Target Declaration.

Exact statement aligned with `google-deepmind/formal-conjectures`
(`FormalConjectures/ErdosProblems/738.lean` at commit
`7424cd74dc8cb7085662442e23285d9fbaa6d8d2`, Apache-2.0).

Attribution note:
The finite Gyárfás–Sumner conjecture (`GS.gyarfas_sumner`) is proved by
Jędrzej Hodor, Freddie Illingworth, Piotr Micek, and Raphael Steiner
(`RaphaelSteiner21/gyarfas-sumner` at commit
`403d60e417e1c7c0c7c25b18bb2e7962ab4c2104`, Apache-2.0; Palomar Registry
`PALOMAR-2026-12-16-000053`, v1). This repository only provides the bridge
to infinite-chromatic-number graphs via the classical de Bruijn–Erdős
compactness theorem (1951).
-/
module

public import Mathlib.Combinatorics.SimpleGraph.Acyclic
public import Mathlib.Combinatorics.SimpleGraph.Clique
public import Mathlib.Combinatorics.SimpleGraph.Coloring.Vertex
public import Mathlib.Combinatorics.SimpleGraph.Copy

@[expose] public section

namespace Erdos738

/--
Erdős Problem #738 (JSP-000606):
If `G` has infinite chromatic number and is triangle-free (contains no `K₃`),
then `G` contains every finite tree `T` as an induced subgraph.
-/
def Target : Prop :=
  ∀ {V : Type} (G : SimpleGraph V), G.chromaticNumber = ⊤ → G.CliqueFree 3 →
    ∀ {W : Type} [Fintype W] (T : SimpleGraph W), T.IsTree → T.IsIndContained G

end Erdos738
