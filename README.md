# Path-Complete Closure Certificates (PC-CCs)

<p align="center">
  <strong>Formal verification of persistence in switched systems using relational closure certificates and path-complete graphs.</strong>
</p>

<p align="center">
  Reproducibility package for<br>
  <strong>Formal Verification of Switched Systems via Path-Complete Closure Certificates</strong>
</p>

<p align="center">
  <strong>Lead author & repository maintainer:</strong> Reza Iraji<br>
  <strong>Coauthors:</strong> Felipe Galarza-Jimenez and Majid Zamani
</p>

<p align="center">
  <img src="pccc_diagram.png" alt="Path-Complete Closure Certificate diagram" width="720">
</p>

---

## What this repository demonstrates

A Path-Complete Closure Certificate combines two ideas:

1. a **relational closure certificate** that reasons about pairs of reachable states; and
2. a **path-complete graph** that distributes certificate conditions across switching modes.

The target property is persistence: trajectories may enter a designated finite-visit set several times, but must eventually leave it permanently. In temporal-logic notation, this is the infinite-horizon property

\[
\mathbf{F}\mathbf{G}\,\neg X_{\mathrm{vf}}.
\]

The revised computational package focuses on the cases that matter most for this property: non-vacuous repeated visits, relational dependence on both source and destination states, explicit graph indexing, exact low-degree certificates, and strict reproducibility.

## Main verified results

| Result | Verification |
|---|---|
| **Scalable nonlinear benchmark** | Same degree-2 relational PC-CC works for dimensions `n = 2, 4, 8, 16` |
| **Non-vacuous repeated visits** | Exactly four visits to the finite-visit set in the slow execution |
| **Exact PC-CC3 descent margin** | `475/3904 > 0` |
| **Fixed multipliers** | `s2 = 1`, `s3a = 0`, `s3b = 41/20` |
| **Graph-indexed benchmark** | Four distinct degree-2 functions `C_pq(x,y)` on a two-node path-complete graph |
| **Matched one-node comparison** | Sparse one-node templates violate PC-CC1 by `-315`, `-240`, and `-52.5` |
| **Corrected platoon behavior** | Exactly four positive-time visits; state domain is forward invariant |
| **Forward-invariance margins** | `0.62` in mode 1 and `0.68` in mode 2 |
| **Repository regression suite** | 28 tests pass with strict solver-status guardrails |

The exact benchmark certificate is

\[
C(x,y)=500\left[(y_1-x_1)\left(\frac65-y_1\right)-\frac1{20}(1-x_1)\right],
\]

which is genuinely relational because it contains the mixed term `x_1 y_1`.

## Why the revision exists

The original computational record contained a degree-6/four-visit platoon claim that does not withstand re-verification. The revision therefore does **not** attempt to preserve that result.

The audit found that:

- the legacy platoon sets permit at most one positive-time visit;
- archived high-degree runs terminated with `SLOW_PROGRESS` rather than strict optimality;
- the degree-4 archived solution is the zero polynomial;
- using `s3a = 1` cancels the leading PC-CC3 term and cannot certify genuine repeated visits with nonnegative `s3b`;
- the submitted two-node polynomials collapse to destination-indexed state functions and therefore do not demonstrate the intended relational graph mechanism.

The archived legacy solver outputs are **not publication-grade certificates** and are retained only for provenance.

Those issues are corrected here with exact analyses, replacement benchmarks, strict solver acceptance, and explicit claim boundaries.

> **Scientific policy:** `SLOW_PROGRESS`, `ALMOST_OPTIMAL`, rounded coefficients, zero polynomials, or unvalidated numerical candidates are never reported as certificates.

## Quick verification

### Complete solver-free check

```bash
python scripts/run_all_checks.py
```

Expected ending:

```text
Ran 28 tests
OK
All PCCC repository checks passed.
```

### Exact Julia checks

These programs reproduce the principal analytical evidence without a commercial solver:

```bash
julia ScalableExample/explicit_degree2_certificate.jl 8
julia GraphIndexedExample/explicit_graph_certificate.jl 8
julia ComplexExample/verify_normalized_model.jl
```

Representative output includes:

```text
finite-visit times = [5, 6, 7, 8]
certificate degree = 2
exact SOS-3 margin = 475//3904
```

and, for the graph-indexed benchmark,

```text
C_11(x,y)=C0(x1,y1)
C_12(x,y)=C0(x1,y2)
C_21(x,y)=C0(x2,y1)
C_22(x,y)=C0(x2,y2)
matched one-node PC-CC1 witnesses = -315, -240, -105/2
```

## Repository structure

```text
PCCC/
├── ScalableExample/          exact degree-2 benchmark for arbitrary dimension
├── GraphIndexedExample/      two-node graph-indexed benchmark and comparisons
├── ComplexExample/           audited platoon model and strict SOS searches
├── SimpleExample/            tutorial example retained for provenance
├── manuscript/               replacement LaTeX fragments for the revision
├── results/                  generated exact traces and audit artifacts
├── scripts/                  reproducibility and audit utilities
├── tests/                    regression and guardrail tests
├── SIMULATION_RESULTS.md     verified numerical and exact result record
├── REVIEWER_SIMULATION_AUDIT.md
├── REVIEWER_RESPONSE_MATRIX.md
├── REVIEWER_EVIDENCE_INDEX.md
├── DRAFT_RESPONSE_TO_REVIEWERS.md
└── REPRODUCIBILITY.md
```

### Recommended entry points

- **Understand the main certificate:** `ScalableExample/Scalable_CaseStudy.md`
- **Understand the graph advantage:** `GraphIndexedExample/Graph_Indexed_CaseStudy.md`
- **Inspect the corrected platoon:** `ComplexExample/Complex_CaseStudy.md`
- **Review all reproduced results:** `SIMULATION_RESULTS.md`
- **Map evidence to reviewer comments:** `REVIEWER_EVIDENCE_INDEX.md`
- **Reproduce the complete package:** `REPRODUCIBILITY.md`

## Strict SOS environment

The exact results above do not require MOSEK. The numerical synthesis experiments do.

The project targets Julia 1.11 or later and is exercised with Julia 1.12 in CI. TSSOS is pinned to upstream tag `v1.5.2` in `Project.toml`.

Instantiate the project:

```bash
julia --project=. -e 'using Pkg; Pkg.instantiate(); Pkg.status()'
```

PowerShell:

```powershell
julia --project=. -e "using Pkg; Pkg.instantiate(); Pkg.status()"
```

With a licensed MOSEK installation:

```bash
julia --project=. ComplexExample/pccc_onenode.jl
julia --project=. ComplexExample/pccc_twonode.jl
julia --project=. ScalableExample/sos_verify_degree2.jl
```

A numerical certificate is accepted only if all of the following hold:

- JuMP termination status is `MOI.OPTIMAL`;
- primal status is `MOI.FEASIBLE_POINT`;
- all extracted coefficients are finite;
- deterministic implication residual checks pass; and
- the explicit four-visit witness passes reachability, segment, and descent checks.

## Corrected platoon: what the solver runs actually say

The corrected platoon is retained as an audited physical example, but **no strict polynomial PC-CC has been claimed for it**.

Licensed physical-coordinate searches found:

| Configuration | Outcome |
|---|---|
| One node, degree 2, minimum Putinar order | Four tested tuples infeasible; two `SLOW_PROGRESS` |
| One node, degree 4 | All tested tuples `SLOW_PROGRESS` |
| One node, degree 6 | All tested tuples `SLOW_PROGRESS` |
| Two nodes, degree 2, minimum Putinar order | All six tested tuples infeasible |
| Degree 2, one extra Putinar order, `(1,0,2.05)` | Both graphs `SLOW_PROGRESS/NO_SOLUTION` |

The matched higher-order degree-2 models contained:

- **4,989 JuMP variables** for one node;
- **23,292 JuMP variables** for two nodes.

These are bounded computational results for the tested templates, multiplier tuples, and relaxation orders. They are **not** proofs that unrestricted polynomial PC-CCs do not exist.

To separate conditioning from formulation effects, the repository also provides the equivalent normalized coordinates

\[
a=x_2/6,\qquad d=(x_2-x_1)/6,
\]

with `0 <= d <= a <= 1`. The transformation preserves the dynamics and four-visit behavior exactly.

## Search controls

The strict platoon scripts expose independent controls for certificate degree, Putinar order, fixed multipliers, and numerical coordinates:

| Environment variable | Meaning |
|---|---|
| `PCCC_DEGREES` | certificate degrees, e.g. `2` or `2,4` |
| `PCCC_SOS_ORDER_OFFSETS` | extra Putinar relaxation order |
| `PCCC_MULTIPLIERS` | semicolon-separated `s2,s3a,s3b` triples |
| `PCCC_COORDINATES` | `physical` or `normalized_gap` |
| `PCCC_MOSEK_LOG=1` | display MOSEK diagnostic output |

Example:

```powershell
$env:PCCC_COORDINATES = "normalized_gap"
$env:PCCC_DEGREES = "2"
$env:PCCC_SOS_ORDER_OFFSETS = "0,1"
$env:PCCC_MULTIPLIERS = "1,0,2.05"

julia --project=. ComplexExample/pccc_onenode.jl
julia --project=. ComplexExample/pccc_twonode.jl
```

Increasing the Putinar order changes the SOS representation; it does **not** change the degree of the unknown PC-CC polynomial.

## Claims supported by this repository

The revised manuscript may state that the replacement graph-indexed benchmark:

- operates in dimensions above two;
- exhibits exactly four finite-set visits in the demonstrated slow execution;
- uses four distinct degree-2 relational functions;
- satisfies PC-CC1, PC-CC2, and a non-vacuous PC-CC3;
- has exact PC-CC3 margin `475/3904`;
- demonstrates a graph advantage over three matched sparse one-node templates.

The repository does **not** support claims of:

- a strict corrected-platoon SOS certificate;
- global nonexistence of an unrestricted one-node polynomial PC-CC;
- superiority over external verification tools without a separate controlled comparison.

## Reproducibility and provenance

The repository deliberately separates three evidence levels:

1. **Exact evidence** - rational identities, explicit factorizations, analytical bounds, and solver-free checks.
2. **Audited behavioral evidence** - exact trajectory and forward-invariance calculations for the platoon.
3. **Licensed numerical synthesis** - accepted only under strict status and full-precision validation rules.

Important reviewer-facing documents:

- `SIMULATION_RESULTS.md` - consolidated reproduced results;
- `REVIEWER_SIMULATION_AUDIT.md` - audit of the previous computational claims;
- `REVIEWER_RESPONSE_MATRIX.md` - comment-by-comment revision status;
- `REVIEWER_EVIDENCE_INDEX.md` - direct mapping from reviewer concerns to evidence;
- `DRAFT_RESPONSE_TO_REVIEWERS.md` - proposed response language;
- `metadata/reproducibility_manifest.json` - machine-readable provenance and limitations.

## Citation and authorship

This repository is the reproducibility and reviewer-evidence package for:

> **Formal Verification of Switched Systems via Path-Complete Closure Certificates**

Paper authors:

- **Reza Iraji** - lead author; repository maintainer
- Felipe Galarza-Jimenez
- Majid Zamani

See `CITATION.cff` for machine-readable citation metadata and `AUTHORS.md` for repository stewardship.

---

<p align="center">
  <strong>Reproducible evidence over optimistic solver output.</strong><br>
  Every publication-facing claim in this repository is either exactly verified, explicitly bounded, or clearly marked as unresolved.
</p>
