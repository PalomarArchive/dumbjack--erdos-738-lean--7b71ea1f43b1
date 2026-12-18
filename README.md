# Erdős Problem #738 (JSP-000606) — Lean 4 Bridge Formalization

A minimal, machine-checked Lean 4 (`v4.36.0`) formalization of [Erdős Problem #738](https://www.erdosproblems.com/738) (cataloged as `JSP-000606` in `TheJustinSunPrize/awards`):

> Every triangle-free simple graph of infinite chromatic number contains every finite tree as an induced subgraph.

This repository provides **only** the target declaration (`Targets.lean`, aligned with `google-deepmind/formal-conjectures`) and the classical de Bruijn–Erdős (1951) compactness bridge (`Erdos738Bridge.lean`, 95 lines) applying the finite Gyárfás–Sumner conjecture (`GS.gyarfas_sumner`) at `k = 2`.

## Attribution & Scope

- **Finite Gyárfás–Sumner conjecture (`GS.gyarfas_sumner`):** Proved and formalized by **Jędrzej Hodor, Freddie Illingworth, Piotr Micek, and Raphael Steiner** in [`RaphaelSteiner21/gyarfas-sumner`](https://github.com/RaphaelSteiner21/gyarfas-sumner/tree/403d60e417e1c7c0c7c25b18bb2e7962ab4c2104) (commit `403d60e417e1c7c0c7c25b18bb2e7962ab4c2104`, Apache-2.0; Palomar Registry `PALOMAR-2026-12-16-000053`, v1). Per the upstream `README.md` and `formalization.yaml`, the authors attribute all new proof ideas to LLMs and report that the Lean proofs were generated with GPT-6 / OpenAI Codex. This repository imports `Solution` as a pinned Lake dependency without vendoring or modifying upstream files, and does **not** claim authorship of `GS.gyarfas_sumner`.
- **Target statement (`Targets.lean`):** Adapted verbatim from [`google-deepmind/formal-conjectures`](https://github.com/google-deepmind/formal-conjectures/blob/7424cd74dc8cb7085662442e23285d9fbaa6d8d2/FormalConjectures/ErdosProblems/738.lean) (`FormalConjectures/ErdosProblems/738.lean`, commit `7424cd74dc8cb7085662442e23285d9fbaa6d8d2`, SHA-256 `59b3f5799b33e76b21b7646de837a6e00dbf506bdc2bd8c9ac057a19eb7ac8aa`, Apache-2.0).
- **Compactness bridge (`Erdos738Bridge.lean`):** Self-contained Tychonoff proof of `Erdos738.deBruijnErdos` and reduction `Erdos738.erdos_738 : Erdos738.Target` by Hong Haomiao (`dumbjack`), produced with AI assistance and verified locally.

### Upstream Manuscript Status

As of 2026-12-18, upstream `RaphaelSteiner21/gyarfas-sumner` lists its source manuscript as unpublished/private (`"The source is private."` in `formalization.yaml`) while releasing only the Lean certificate pending a human-written exposition. This repository is published for open reproducibility and timestamped record-keeping; it does not mirror upstream proof source or claim that a public human-readable proof of Gyárfás–Sumner has already been released.

## Formal Statement

In `Targets.lean`:

```lean
def Target : Prop :=
  ∀ {V : Type} (G : SimpleGraph V), G.chromaticNumber = ⊤ → G.CliqueFree 3 →
    ∀ {W : Type} [Fintype W] (T : SimpleGraph W), T.IsTree → T.IsIndContained G
```

Main exported theorems in `Erdos738Bridge.lean` (namespace `Erdos738`):

- `Erdos738.deBruijnErdos`: if every finite induced subgraph of `G` is `c`-colorable, then `G` is `c`-colorable.
- `Erdos738.erdos_738 : Erdos738.Target`: exact statement of Erdős Problem #738 (`Type 0` universes, `[Fintype W]`), verified syntactically against the `FormalConjectures` signature in `scripts/check.lean`.

## Pinned Dependencies

| Component | Repository / Version | Pinned Commit | License |
| --- | --- | --- | --- |
| Lean / Lake | `leanprover/lean4:v4.36.0` (Lake `5.0.0-src+611c117`) | `611c117bfaf7b7ae1cfcf246ce6fba31e8f509e9` | Apache-2.0 |
| `mathlib` | `leanprover-community/mathlib4` | `fc4f59e577feb1a4956671bc04ac18aaaf8cd842` | Apache-2.0 |
| `GyarfasSumner` | `RaphaelSteiner21/gyarfas-sumner` | `403d60e417e1c7c0c7c25b18bb2e7962ab4c2104` | Apache-2.0 |

Transitive Mathlib dependencies are pinned in `lake-manifest.json`. Upstream `Challenge.lean` (which contains the upstream challenge `sorry`) is **not** imported or built by `Targets` or `Erdos738Bridge`.

## Verification Summary (2026-12-18)

Verified on `arm64-apple-darwin24.6.0` (Apple Silicon, 10 CPU cores, 16 GB RAM) against Lean `v4.36.0` with a local precompiled Mathlib `fc4f59e5` cache and pinned `GyarfasSumner@403d60e4` supplied offline via Lake `--packages` (without altering `lake-manifest.json`):

| Check | Result | Timing | Notes |
| --- | --- | --- | --- |
| `lake build` (initial) | Pass (exit `0`) | `24.529s` | 2,746 jobs: `Targets`, 67 reachable `GyarfasSumner` modules, `Erdos738Bridge`; 0 errors, 0 warnings |
| `lake --wfail build Targets Erdos738Bridge` | Pass (exit `0`) | `871ms` | Final build after pruning unused `Mathlib.Topology.Constructions` and making `Solution` a private `import` |
| `lean -DrelaxedAutoImplicit=false` | Pass (exit `0`) | — | Run on `Targets.lean` and `Erdos738Bridge.lean`; 0 warnings |
| `lake env lean scripts/check.lean` | Pass (exit `0`) | — | Exact signature match; both `deBruijnErdos` and `erdos_738` use strictly `[propext, Classical.choice, Quot.sound]` |
| `lake env leanchecker --fresh Erdos738Bridge` | Pass (exit `0`) | `87.909s` | Fresh kernel replay; empty output (0 bytes) |
| `leanexport` (`lean4export 3.1.0`, format `3.1.0`) | Pass (exit `0`) | `4.485s` | Exported `Erdos738.erdos_738`: `129M`, `2,542,806` NDJSON lines |
| `con-ron --verified --jobs=4` | Pass (exit `0`) | `4.885s` | Accepted `16,313` declarations (1 in-process `Lean.Syntax` inductive block, 30 generated records) |
| `nanoda_bin 0.4.17` | Pass (exit `0`) | `4.816s` | Checked `17,418` declarations, `0` typechecker errors; 3 axioms only (`unpermitted_axiom_hard_error: true`); 1 harmless pretty-printer message: `"Unable to print axioms"` |
| `python3 scripts/audit.py` | Pass (exit `0`) | — | `0` forbidden tokens, `0` host-local path leaks, all `SHA256SUMS.txt` entries verified |

Raw verification logs are saved under `evidence/`.

### Key Digests (SHA-256)

- `Targets.lean`: `e1253895edcfb2eb9cb5967d2e428ec48114a3027d489e85ea64d9b3a2660ad9`
- `Erdos738Bridge.lean`: `393af7ee4acbfbf0bf934a8817fc81c4d97424876b5a61c804d2dee4fcc66d3f`

## Reproduction

```bash
gh repo clone dumbjack/erdos-738-lean
cd erdos-738-lean
lake exe cache get
lake build
lake env lean scripts/check.lean
```

Or run `./reproduce.sh` (which also runs `lean -DrelaxedAutoImplicit=false`, `scripts/audit.py`, and any of `leanchecker`, `con-ron`, or `nanoda_bin` available on `PATH`). Note that `GyarfasSumner` does not publish prebuilt `.olean` releases, so Lake builds its 67 reachable modules from source (~25s on Apple Silicon).

## License

Licensed under the Apache License, Version 2.0. See `LICENSE`.

## Palomar verification

Comparator checks both theorems in `Erdos738Bridge` against a separate
Mathlib-only specification in `Erdos738Challenge.lean`. Its two intentional
`sorry` placeholders belong solely to the specification. Neither is imported
by the proof. The verification logs above describe the original proof commit
`7ccd8d5`.

To see why the reduction works, fix a finite tree missing from the graph.
Every finite induced subgraph is triangle-free and still omits that tree.
The finite Gyárfás–Sumner theorem therefore gives a single color bound for
all these subgraphs. Compactness gives a coloring of the entire graph with
that same bound, contradicting infinite chromatic number.
