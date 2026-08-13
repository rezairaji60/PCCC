# Path-Complete Closure Certificates (PC-CCs)

**Lead author and repository maintainer:** Reza Iraji  
**Paper coauthors:** Felipe Galarza-Jimenez and Majid Zamani

Reviewer-facing simulation code, exact certificates, audit records, manuscript snippets, and reproducibility material for the paper **“Formal Verification of Switched Systems via Path-Complete Closure Certificates.”**

![PC-CC Diagram](pccc_diagram.png)

## Revision purpose

This repository revision addresses the LCSS editor and reviewer concerns directly. It separates exact evidence from legacy solver output, removes the unsupported degree-6/four-visit claim, demonstrates active PC-CC3 behavior above two dimensions, supplies a genuinely graph-indexed relational certificate, proves forward invariance of the platoon domain, and records both successful and negative numerical experiments without overstatement.

## Evidence status

| Item | Result | Evidence status |
|---|---|---|
| Legacy complex platoon | At most one positive-time visit; old four-visit claim is false | Exact audit |
| Corrected platoon sets | Exactly four positive-time visits; domain is forward invariant | Exact behavioral audit |
| Corrected platoon SOS search | No strict certificate in tested physical-coordinate degree/order/multiplier grids | Licensed negative computational result; not a nonexistence proof |
| Scalable nonlinear benchmark | Dimensions 2, 4, 8, 16; degree-2 relational certificate; four visits | Exact solver-free verification |
| Two-node graph-indexed benchmark | Dimensions 3, 4, 8, 16; four distinct degree-2 relational functions | Exact solver-free verification |
| PC-CC3 margin | `475/3904 > 0` with `s2=1`, `s3a=0`, `s3b=41/20` | Exact rational verification; strict order-2 Putinar certificate |
| Matched one-node comparison | PC-CC1 residuals `-315`, `-240`, and `-52.5` | Exact, template-class comparison |

The historical `ComplexExample/*_results.txt` files contain `SLOW_PROGRESS` output and, at degree four, zero polynomials. They are retained only for provenance and are **not publication-grade certificates**.

## One-command verification

```bash
python scripts/run_all_checks.py
```

This runs 28 regression tests, compiles the Python sources, regenerates the audit JSON and trace CSV files in a temporary directory, compares the generated content with the committed results modulo platform newline representation, and verifies authorship, manifest metadata, strict solver-status guardrails, and TSSOS variable-order compatibility.

The exact Julia checks require only Julia Base:

```bash
julia ScalableExample/explicit_degree2_certificate.jl 8
julia GraphIndexedExample/explicit_graph_certificate.jl 8
julia ComplexExample/verify_normalized_model.jl
```

## Repository map

- `SimpleExample/` — submitted one-step platoon tutorial. PC-CC3 is vacuous and the realized polynomial is affine even though the search template has degree at most two.
- `ComplexExample/` — audited platoon model, corrected four-visit sets, forward-invariance proof, physical and normalized leader-gap coordinates, strict solver handling, and licensed synthesis scripts.
- `ScalableExample/` — exact nonlinear benchmark with a common degree-2 relational certificate for arbitrary dimension.
- `GraphIndexedExample/` — strongest reviewer-facing two-node benchmark with four distinct relational certificates and matched one-node failures.
- `results/` — generated JSON and CSV evidence with provenance rules.
- `tests/` — exact regression and repository guardrail tests.
- `manuscript/` — abstract, theorem/SOS edits, and a publication-ready simulation-section replacement.
- `SIMULATION_RESULTS.md` — reproduced exact and licensed numerical results.
- `REVIEWER_SIMULATION_AUDIT.md` — technical audit of the submitted simulation and repository.
- `REVIEWER_RESPONSE_MATRIX.md` — point-by-point action matrix for every reviewer comment.
- `REVIEWER_EVIDENCE_INDEX.md` — concern-to-evidence navigation table.
- `DRAFT_RESPONSE_TO_REVIEWERS.md` — response language for the computational comments.
- `MANUSCRIPT_REVISION_CHECKLIST.md` — remaining resubmission work.
- `metadata/reproducibility_manifest.json` — machine-readable claims, provenance, authorship, and limitations.

## Julia environment and strict SOS searches with MOSEK

The project targets Julia 1.11 or newer; Julia 1.12 is used in CI. TSSOS is sourced from its upstream GitHub repository at stable tag `v1.5.2` through the `[sources]` section of `Project.toml`.

TSSOS v1.5.2 internally performs a reverse binary search over the variable vector passed to `add_psatz!`; the SOS scripts therefore preserve DynamicPolynomials creation order for every such vector. This is a software-interface requirement only and does not change the PC-CC inequalities.

Instantiate the project from the repository root:

```bash
julia --project=. -e 'using Pkg; Pkg.instantiate(); Pkg.status()'
```

Windows PowerShell:

```powershell
julia --project=. -e "using Pkg; Pkg.instantiate(); Pkg.status()"
```

A licensed MOSEK installation is required for the strict numerical searches:

```bash
julia --project=. ComplexExample/pccc_onenode.jl
julia --project=. ComplexExample/pccc_twonode.jl
julia --project=. ScalableExample/sos_verify_degree2.jl
```

A numerical result is exported only when JuMP reports both `MOI.OPTIMAL` and `MOI.FEASIBLE_POINT`, all coefficients are finite, deterministic implication residuals pass, and the explicit four-visit witness satisfies reachability and one-unit descent checks. `SLOW_PROGRESS`, `ALMOST_OPTIMAL`, rounded coefficients, and zero polynomials are never accepted as proof.

## Corrected-platoon numerical results reproduced to date

Physical-coordinate licensed runs produced no accepted certificate:

- one node, degree 2, minimum Putinar order: four tested tuples `INFEASIBLE`, two `SLOW_PROGRESS`;
- one node, degrees 4 and 6, minimum Putinar order: all tested tuples `SLOW_PROGRESS`;
- two nodes, degree 2, minimum Putinar order: all six tested tuples `INFEASIBLE`;
- matched degree-2 tuple `(1,0,2.05)` with one extra Putinar order: one node used 4,989 variables and two nodes used 23,292 variables; both returned `SLOW_PROGRESS/NO_SOLUTION`.

These statements are bounded computational results, not proofs of global certificate nonexistence. Full details are in `SIMULATION_RESULTS.md`.

## Targeted platoon search controls

The strict scripts vary certificate degree, Putinar order, multiplier tuples, and numerical coordinates independently:

- `PCCC_DEGREES`: comma-separated certificate degrees, default `2,4,6`;
- `PCCC_SOS_ORDER_OFFSETS`: nonnegative offsets added to each polynomial's minimum Putinar order, default `0`;
- `PCCC_MULTIPLIERS`: semicolon-separated triples `s2,s3a,s3b`;
- `PCCC_COORDINATES`: `physical` or `normalized_gap`;
- `PCCC_MOSEK_LOG=1`: expose the MOSEK log.

The normalized leader-gap coordinates are

```math
a=x_2/6,\qquad d=(x_2-x_1)/6,
```

with `0 <= d <= a <= 1`. This invertible affine transformation improves coefficient scaling without changing the dynamics, graph, certificate degree, PC-CC inequalities, or visit count.

A matched normalized degree-2 run at minimum and one-higher Putinar order is:

```powershell
$env:PCCC_COORDINATES = "normalized_gap"
$env:PCCC_DEGREES = "2"
$env:PCCC_SOS_ORDER_OFFSETS = "0,1"
$env:PCCC_MULTIPLIERS = "1,0,2.05"

julia --project=. ComplexExample/pccc_onenode.jl
julia --project=. ComplexExample/pccc_twonode.jl

Remove-Item Env:PCCC_COORDINATES
Remove-Item Env:PCCC_DEGREES
Remove-Item Env:PCCC_SOS_ORDER_OFFSETS
Remove-Item Env:PCCC_MULTIPLIERS
```

Normalized results are written to separate files ending in `_normalized_gap_summary.tsv`, so physical-coordinate evidence is not overwritten.

Increasing `PCCC_SOS_ORDER_OFFSETS` changes only the Putinar representation. It does not increase the degree of the unknown PC-CC polynomial.

## Claims appropriate for the revised paper

The revised paper may state that the exact graph-indexed benchmark:

- has dimensions above two;
- exhibits exactly four visits under the slow switching execution;
- has four distinct degree-2 relational certificate functions;
- satisfies PC-CC1--3 with active, non-vacuous PC-CC3;
- has exact PC-CC3 margin `475/3904`;
- defeats three matched sparse one-node templates.

The revised paper must not claim a strict corrected-platoon SOS certificate, unrestricted one-node infeasibility, or an external-method performance advantage until those experiments are completed.

## Attribution and citation

Reza Iraji is the lead author and maintainer of this revision package. The paper is coauthored by Reza Iraji, Felipe Galarza-Jimenez, and Majid Zamani. See `AUTHORS.md` and `CITATION.cff` for formal attribution.
