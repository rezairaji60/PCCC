# Verified simulation results

**Lead author and repository maintainer:** Reza Iraji  
**Paper coauthors:** Felipe Galarza-Jimenez and Majid Zamani

## Reproducibility environment

The exact and numerical checks below were reproduced by Reza Iraji on Windows from the repository `main` branch using:

- Python 3.12;
- Julia 1.12.6;
- TSSOS v1.5.2 from its upstream GitHub release;
- JuMP, MosekTools, and a licensed MOSEK installation.

The exact MOSEK release number and hardware description still need to be captured for the final manuscript table.

## Automated checks

The repository contains 28 regression tests covering the legacy platoon claim, corrected platoon behavior, domain invariance, scalable and graph-indexed benchmarks, exact certificate margins, strict solver-status guardrails, authorship/provenance, and TSSOS variable-order compatibility.

```text
python scripts/run_all_checks.py
Ran 28 tests
OK
All PCCC repository checks passed.
```

The solver-free Julia programs also reproduced the dimension-eight exact results:

```text
julia ScalableExample/explicit_degree2_certificate.jl 8
finite-visit times = [5, 6, 7, 8]
certificate degree = 2; nonzero monomials = 5
exact SOS-3 margin = 475/3904
```

```text
julia GraphIndexedExample/explicit_graph_certificate.jl 8
finite-visit times = [5, 6, 7, 8]
degree = 2 for every C_pq
matched one-node PC-CC1 witnesses = -315, -240, -105/2
```

## Legacy complex-example audit

- Exact minimum second-step leader-follower velocity difference: `5185081/2000000 = 2.5925405`.
- Legacy finite-visit upper bound: `2.5`.
- Maximum positive-time visits: one.
- All archived complex-example solver runs: `SLOW_PROGRESS`; degree 4 returns zero polynomials.
- Conclusion: remove the degree-6/four-visit claim from the paper.

## Corrected platoon behavior

- Initial velocity-difference set: `[3.6,3.8]`.
- Finite-visit velocity-difference set: `[3.2,3.55]`.
- Worst-case witness: `x(0)=(2.4,6)`, repeated mode 1.
- Positive-time visit differences: `3.2552`, `3.2794996608`, `3.399123884430082`, `3.5359885383919654`.
- Fifth-step difference: `3.6654133881372535`; no return follows.
- Forward-invariance margins: `0.62` in mode 1 and `0.68` in mode 2.
- Certificate status: behavioral instance verified; no strict corrected-platoon SOS certificate has been obtained.

## Licensed corrected-platoon synthesis results

All numerical candidates are accepted only when JuMP reports both `OPTIMAL` and `FEASIBLE_POINT` and the full-precision sampled/witness residual checks pass. `SLOW_PROGRESS` is recorded but never treated as proof.

### One-node physical-coordinate search

The initial fixed-grid run tested certificate degrees 2, 4, and 6 with six non-unit multiplier tuples.

| Certificate degree | JuMP variables | Result summary |
|---:|---:|---|
| 2 | 706 | Four tuples `INFEASIBLE`; two `SLOW_PROGRESS`; no primal solution |
| 4 | 19,424 | All six `SLOW_PROGRESS`; no accepted candidate |
| 6 | 219,758 | All six `SLOW_PROGRESS`; no accepted candidate |

The degree-2 matched run with multiplier tuple `(s2,s3a,s3b)=(1,0,2.05)` and one extra Putinar order used orders `(3,3,2)`, 4,989 JuMP variables, and 61 top-level constraint objects. It terminated `SLOW_PROGRESS` with `NO_SOLUTION` and was rejected.

### Two-node physical-coordinate search

At certificate degree 2 and the minimum Putinar orders, all six tested multiplier tuples terminated `INFEASIBLE` with infeasibility certificates. Each model had 2,816 JuMP variables and 308 top-level constraint objects.

The matched `(1,0,2.05)` run with one extra Putinar order used orders `(3,3,2)`, 23,292 JuMP variables, and 308 top-level constraint objects. It terminated `SLOW_PROGRESS` with `NO_SOLUTION` and was rejected.

### Interpretation

These runs establish only a bounded computational statement:

> Under the tested fixed scalar multipliers and Putinar relaxation orders, neither the one-node nor the two-node degree-2 corrected-platoon formulation produced a strict certificate.

They do not prove nonexistence of an unrestricted polynomial PC-CC. They also show that blindly increasing certificate degree or Putinar order causes a large semidefinite-model expansion without validated evidence.

## Normalized leader-gap formulation

To separate poor numerical scaling from relaxation infeasibility, the repository now includes the equivalent coordinates

```math
a=x_2/6,\qquad d=(x_2-x_1)/6,
```

with state domain `0 <= d <= a <= 1`. The normalized initial and finite-visit intervals are

```math
3/5\le d\le19/30,
\qquad
8/15\le d\le71/120.
```

`ComplexExample/verify_normalized_model.jl` checks that this coordinate transformation reproduces both physical modes and the four-visit witness. The normalized SOS search is a conditioning experiment; it does not alter the underlying verification problem or certificate degree.

## Putinar diagnostic for the exact scalable certificate

The degree-2 scalable certificate is valid by exact rational algebra. A separate TSSOS/MOSEK diagnostic tested whether each exact inequality belongs to the selected low-order Putinar quadratic module.

| Condition | First strict certified order through order 4 |
|---|---:|
| PC-CC1, mode 1 | 4 |
| PC-CC1, mode 2 | none (`SLOW_PROGRESS` with a feasible point at order 4) |
| PC-CC2, mode 1 | none |
| PC-CC2, mode 2 | none |
| PC-CC3 | 2 |

The exact PC-CC3 margin remains `475/3904 > 0`. Failure to obtain a particular low-order Putinar representation does not invalidate the exact polynomial inequalities; PC-CC2, for example, has an explicit nonnegative factorization on the box.

## Scalable nonlinear benchmark

- Tested dimensions: `n=2,4,8,16`.
- Maximum visits: four.
- Certificate degree: two.
- Nonzero certificate monomials: five.
- Relational term: `500 x_1 y_1`.
- Fixed multipliers: `s2=1`, `s3a=0`, `s3b=41/20`.
- Exact SOS-3 product-domain margin: `475/3904 = 0.121670081967...`.

The same certificate works for every state dimension because it depends on the progress coordinate while the nonlinear dynamics couple that coordinate to all remaining states.

## Two-node graph-indexed benchmark

- Tested dimensions: `n=3,4,8,16`.
- Graph edges: `(1,1,1)`, `(1,1,2)`, `(1,2,2)`, `(2,2,1)`.
- Four symbolically distinct degree-2 certificates: `C_pq(x,y)=C0(x_p,y_q)`.
- PC-CC3 is non-vacuous with the same exact margin `475/3904`.
- Matched one-node fixed-coordinate templates fail PC-CC1 with exact residuals `-315` and `-240`; the average-coordinate template fails with `-52.5`.
- The comparison is deliberately limited to this sparse template class; it does not assert global nonexistence of an unrestricted one-node polynomial certificate.

## Structural problem sizes for the platoon graphs

Before Positivstellensatz domain multipliers are expanded, the one-node graph has `2` SOS-1 conditions, `2` SOS-2 conditions, and `1` SOS-3 condition (`5` total). The submitted two-node graph has `4`, `8`, and `8`, respectively (`20` total). A full quadratic template in the four pair variables `(x,y)` has `15` coefficients, so the one-node and two-node certificate families contain `15` and `60` free certificate coefficients before multiplier variables are added.

The reported `constraints` values from JuMP count top-level constraint objects/cones, not scalar coefficient-matching equations or PSD cone dimensions. A final reviewer-facing complexity table should report both JuMP-level counts and expanded cone dimensions.
