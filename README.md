# Path-Complete Closure Certificates (PC-CCs)

**Lead author and repository maintainer:** Reza Iraji  
**Paper coauthors:** Felipe Galarza-Jimenez and Majid Zamani

Reviewer-facing simulation code, exact certificates, audit records, manuscript snippets, and reproducibility material for the paper **“Formal Verification of Switched Systems via Path-Complete Closure Certificates.”**

![PC-CC Diagram](pccc_diagram.png)

## Revision purpose

This repository revision addresses the LCSS editor and reviewer concerns directly. It separates exact evidence from legacy solver output, replaces the unsupported degree-6/four-visit claim, demonstrates active PC-CC3 behavior above two dimensions, supplies a genuinely graph-indexed relational certificate, proves forward invariance of the platoon domain, and records the remaining work that must be completed before resubmission.

## Evidence status

| Item | Result | Evidence status |
|---|---|---|
| Legacy complex platoon | At most one positive-time visit; old four-visit claim is false | Exact audit |
| Corrected platoon sets | Exactly four positive-time visits; domain is forward invariant | Exact behavioral audit; SOS synthesis pending |
| Scalable nonlinear benchmark | Dimensions 2, 4, 8, 16; degree-2 relational certificate; four visits | Exact solver-free verification |
| Two-node graph-indexed benchmark | Dimensions 3, 4, 8, 16; four distinct degree-2 relational functions | Exact solver-free verification |
| PC-CC3 margin | `475/3904 > 0` with `s2=1`, `s3a=0`, `s3b=41/20` | Exact rational verification |
| Matched one-node comparison | PC-CC1 residuals `-315`, `-240`, and `-52.5` | Exact, template-class comparison |
| Corrected platoon MOSEK certificate | Not claimed | Licensed strict solve still required |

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
```

## Repository map

- `SimpleExample/` — submitted one-step platoon tutorial. PC-CC3 is vacuous and the realized polynomial is affine even though the search template has degree at most two. Active scripts now require strict solver status and preserve the historical logs only as provenance.
- `ComplexExample/` — audited platoon model, corrected four-visit sets, forward-invariance proof, strict solver-status handling, and licensed synthesis scripts.
- `ScalableExample/` — exact nonlinear benchmark with a common degree-2 relational certificate for arbitrary dimension.
- `GraphIndexedExample/` — strongest reviewer-facing two-node benchmark with four distinct relational certificates and matched one-node failures.
- `results/` — generated JSON and CSV evidence with provenance rules.
- `tests/` — exact regression and repository guardrail tests.
- `manuscript/` — abstract, theorem/SOS edits, and a publication-ready simulation-section replacement.
- `REVIEWER_SIMULATION_AUDIT.md` — technical audit of the submitted simulation and repository.
- `REVIEWER_RESPONSE_MATRIX.md` — point-by-point action matrix for every reviewer comment.
- `REVIEWER_EVIDENCE_INDEX.md` — concern-to-evidence navigation table.
- `DRAFT_RESPONSE_TO_REVIEWERS.md` — response language for the computational comments.
- `MANUSCRIPT_REVISION_CHECKLIST.md` — remaining resubmission work.
- `metadata/reproducibility_manifest.json` — machine-readable claims, provenance, authorship, and limitations.

## Julia environment and strict SOS searches with MOSEK

The project targets Julia 1.11 or newer; Julia 1.12 is used in CI. TSSOS is sourced from its upstream GitHub repository at the stable `v1.5.2` tag through the `[sources]` section of `Project.toml`, because TSSOS is not resolved from Julia's General registry in this environment.

TSSOS v1.5.2 internally performs a reverse binary search over the variable vector passed to `add_psatz!`; the SOS scripts therefore preserve DynamicPolynomials creation order for every such vector. This is a software-interface requirement only and does not change the PC-CC inequalities or optimization problem.

From the repository root, first instantiate the environment:

```bash
julia --project=. -e 'using Pkg; Pkg.instantiate(); Pkg.status()'
```

On Windows PowerShell the equivalent command is:

```powershell
julia --project=. -e "using Pkg; Pkg.instantiate(); Pkg.status()"
```

A licensed MOSEK installation is then required for the corrected platoon searches and optional SOS verification:

```bash
julia --project=. ComplexExample/pccc_onenode.jl
julia --project=. ComplexExample/pccc_twonode.jl
julia --project=. ScalableExample/sos_verify_degree2.jl
```

A numerical result is exported as a certificate only when JuMP reports both `MOI.OPTIMAL` and `MOI.FEASIBLE_POINT`, all coefficients are finite, deterministic implication residuals pass, and the explicit four-visit witness satisfies reachability and one-unit descent checks. `SLOW_PROGRESS`, `ALMOST_OPTIMAL`, rounded coefficients, and zero polynomials are never accepted as proof.

### Targeted platoon search controls

The strict platoon scripts support three environment variables so follow-up experiments can vary one source of conservatism at a time:

- `PCCC_DEGREES`: comma-separated certificate degrees, default `2,4,6`.
- `PCCC_SOS_ORDER_OFFSETS`: comma-separated nonnegative offsets added to each polynomial's minimum admissible Putinar order, default `0`.
- `PCCC_MULTIPLIERS`: semicolon-separated triples `tau_s2,tau_3a,tau_3b`. The unit value `tau_3a=1` is rejected for repeated-visit claims.

The default multiplier grid now includes the exact scalable-example value `tau_3b=41/20=2.05`.

A controlled degree-2, one-order-higher, single-multiplier two-node run on PowerShell is:

```powershell
$env:PCCC_DEGREES = "2"
$env:PCCC_SOS_ORDER_OFFSETS = "1"
$env:PCCC_MULTIPLIERS = "1,0,2.05"
julia --project=. ComplexExample/pccc_twonode.jl
Remove-Item Env:PCCC_DEGREES,Env:PCCC_SOS_ORDER_OFFSETS,Env:PCCC_MULTIPLIERS
```

The summary TSV records the offset and the resulting SOS-1, SOS-2, and SOS-3 orders. Increasing the order changes only the Putinar representation; it does not increase the degree of the unknown PC-CC polynomial.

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
