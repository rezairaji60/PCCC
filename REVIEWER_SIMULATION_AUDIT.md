# LCSS reviewer simulation audit

**Lead author and repository maintainer:** Reza Iraji  
**Paper coauthors:** Felipe Galarza-Jimenez and Majid Zamani

This document records the computational audit of the submitted manuscript, the historical `HyConSys/PCCC` repository, and the reproduced revision experiments in `AC-Disaster-Consulting/PCCC`. It is deliberately conservative: only analytically proved statements, deterministic checks, or licensed numerical runs with explicitly reported statuses are called verified.

## Executive finding

The degree-6/four-visit claim on the original repository branch is not supported by the archived code and logs. The two complex-example scripts fix

```text
tau_s2 = tau_3a = tau_3b = 1
```

and classify `MOI.SLOW_PROGRESS` as success. The corresponding result files report `SLOW_PROGRESS` at every attempted degree; at degree 4 they return the zero polynomial. This is incompatible with the claimed repeated-visit certificate and must not be cited in a revised paper.

The reviewer observation about the unit multiplier is correct. With `tau_3a = 1`, the `C_pq(x0,y)` terms cancel in PC-CC3. For nonnegative `tau_3b`, any pair of genuinely certified visits makes the remaining left-hand side strictly negative. A unit-multiplier program can therefore satisfy PC-CC3 only vacuously on a repeated-visit instance.

The corrected physical-coordinate platoon searches have now been executed with a licensed MOSEK installation under strict acceptance criteria. None of the tested one-node or two-node configurations produced an accepted corrected-platoon certificate. These are bounded negative computational results for specific certificate degrees, fixed multipliers, and Putinar orders; they are not global polynomial nonexistence proofs.

## Findings and fixes

| Reviewer concern | Audit finding | Revision response |
|---|---|---|
| PC-CC3 is vacuous in the paper | Confirmed for the simple platoon | The simple case is labeled tutorial-only; the scalable benchmark exercises PC-CC3 non-vacuously. |
| Four-visit result should be in the paper | The legacy four-visit repository claim is not reproducible | A verified four-visit scalable benchmark and a corrected four-visit platoon configuration are documented. |
| Unit multipliers cannot certify repeated visits | Confirmed algebraically and by regression test | `tau_3a = 1` is rejected; the explicit benchmark uses `s3a = 0`, `s3b = 41/20`. |
| Current two-node certificates collapse to state-only functions | Confirmed in submitted coefficients | The exact replacement contains mixed source/destination terms; no corrected-platoon graph advantage is claimed. |
| State dimension is only two | Confirmed | `ScalableExample` supports any `n >= 2`; the recommended table reports `n = 4, 8, 16`. |
| Forward invariance is missing | Confirmed omission | Exact lower velocity-difference bounds `0.62` and `0.68`, together with component bounds, are derived and tested. |
| Solver times and problem sizes are missing | Confirmed | Strict logs include degree, actual Putinar orders, multipliers, statuses, time, variables, constraints, and validation residuals. |
| Richer graphs increase cost through `|V|^3` PC-CC3 constraints | Confirmed | Structural scaling and reproduced one-node/two-node sizes are documented. |

## Audit of the legacy complex platoon sets

The legacy repository uses

```text
X0:  2.5 <= x2-x1 <= 3.0
Xvf: 1.0 <= x2-x1 <= 2.5
```

These sets touch at `x2-x1 = 2.5`; they do not generate four positive-time visits. Mode 1 minimizes the leader–follower velocity difference because it maximizes the follower velocity, and the difference map is increasing in the current difference and decreasing in the leader velocity. The exact minimum second-step value is

```text
min (x2(2)-x1(2)) = 5,185,081 / 2,000,000 = 2.5925405 > 2.5,
```

attained at `x(0) = (3.5, 6)` under modes `(1,1)`. After two steps, the leader velocity is at most `80294/15625 = 5.138816`, below the threshold at which `x2-x1 >= 2.5` becomes forward invariant. Hence the legacy scenario has at most one positive-time visit to `Xvf`.

## Corrected four-visit platoon configuration

The audited non-vacuous platoon configuration is

```text
X0:  3.6 <= x2-x1 <= 3.8
Xvf: 3.2 <= x2-x1 <= 3.55
```

The sets are disjoint. The worst-case trajectory is mode 1 repeated from `x(0) = (2.4, 6)`. Its velocity differences are

| time | `x2-x1` |
|---:|---:|
| 1 | 3.2552000000 |
| 2 | 3.2794996608 |
| 3 | 3.3991238844 |
| 4 | 3.5359885384 |
| 5 | 3.6654133881 |

Thus exactly four positive-time visits occur. Mode 1 minimizes the difference at every time, so all other switching sequences leave no later than this witness. Once the fifth-step difference is above `3.55`, the leader velocity is already below the exact invariant-region threshold, so no return is possible.

## Forward invariance of the platoon domain

The leader update belongs to `[2,5.36]`. The follower update belongs to `[0,4.74]` in mode 1 and `[0,4.68]` in mode 2. The post-transition leader–follower velocity difference is minimized at `x1=x2=6`, giving

```text
mode 1: 0.62 = 31/50,
mode 2: 0.68 = 17/25.
```

Therefore both transition maps preserve

```text
0 <= x1 <= x2 <= 6.
```

## Licensed corrected-platoon synthesis audit

Reza Iraji reproduced the strict search on Windows with Julia 1.12.6, TSSOS v1.5.2, MosekTools, and a licensed MOSEK installation. The exact MOSEK release and hardware configuration still need to be captured for the final paper.

The acceptance rule is intentionally strict: only `OPTIMAL` plus `FEASIBLE_POINT`, finite full-precision coefficients, nonnegative deterministic sampled implication residuals, and nonnegative explicit four-visit witness margins can produce an exported certificate.

### One-node physical-coordinate results

| Certificate degree | JuMP variables | Reproduced result |
|---:|---:|---|
| 2 | 706 | Four tested tuples `INFEASIBLE`; two `SLOW_PROGRESS`; no primal solution |
| 4 | 19,424 | All tested tuples `SLOW_PROGRESS`; no accepted candidate |
| 6 | 219,758 | All tested tuples `SLOW_PROGRESS`; no accepted candidate |

For the matched degree-2 tuple `(s2,s3a,s3b)=(1,0,2.05)` with one additional Putinar order, the actual orders were `(3,3,2)`. The model had 4,989 variables and 61 top-level constraint objects, and returned `SLOW_PROGRESS/NO_SOLUTION`.

### Two-node physical-coordinate results

At degree 2 and minimum Putinar orders, all six tested fixed-multiplier tuples returned `INFEASIBLE` with infeasibility certificates. Each model had 2,816 variables and 308 top-level constraint objects.

For the matched `(1,0,2.05)` offset-1 run, the actual orders were `(3,3,2)`. The model had 23,292 variables and 308 top-level constraint objects, and returned `SLOW_PROGRESS/NO_SOLUTION`.

### Interpretation

The licensed runs support only the following bounded statement:

> Under the tested fixed scalar multipliers and Putinar relaxation orders, neither the one-node nor the two-node corrected-platoon formulation produced a strict degree-2 certificate.

They do not establish unrestricted one-node or two-node polynomial infeasibility. They also do not demonstrate a graph advantage on the corrected platoon. The two-node offset-1 model was approximately 4.67 times larger in JuMP variables than the one-node model without improving the solver status.

## Equivalent normalized leader-gap formulation

To distinguish numerical scaling from relaxation infeasibility, define

```text
a = x2/6,
d = (x2-x1)/6.
```

Then `0 <= d <= a <= 1`. The repository implements the exact transformed dynamics, initial set, finite-visit set, and all five affine images of the physical domain generators. Each normalized generator equals its physical counterpart divided by the positive factor 6, so the coordinate experiment preserves the low-order quadratic module rather than silently deleting a redundant generator.

`ComplexExample/verify_normalized_model.jl` checks:

- the coordinate round trip;
- both mode dynamics;
- every transformed domain, initial-set, and finite-visit generator;
- the complete corrected witness;
- the visit times `[1,2,3,4]`.

The normalized search is a conditioning diagnostic. It does not change the switched system, graph, certificate degree, PC-CC inequalities, or persistence property.

## Dimension-scalable networked-coordination degree-2 benchmark

For `x = (z,u) in [0,1] x [-1,1]^(n-1)`, define

```text
q(u) = sum(u_i^2)/(n-1)
z+   = z + (1-z) r_sigma(u)
r_1  = 2/5 + q/10
r_2  = 3/10 + 2q/25
```

with mode-dependent contractions on the `u` coordinates. Let

```text
X0  : 0 <= z <= 1/20
Xvf : 4/5 <= z <= 19/20.
```

The slow trajectory (`mode 2`, `u = 0`, `z(0)=0`) visits `Xvf` at times 5--8 and exits at time 9. Since every mode satisfies `r_sigma >= 3/10`, no trajectory can have more than four visits.

A common, relational, degree-2 certificate valid for every dimension is

```text
C(x,y) = 500 ((y_1-x_1)(6/5-y_1) - (1/20)(1-x_1)).
```

It contains the cross term `x_1 y_1`. With fixed premise multipliers

```text
s2 = 1,  s3a = 0,  s3b = 41/20,
```

PC-CC3 has exact global margin

```text
475/3904 = 0.121670081967... > 0
```

on `X0 x Xvf x Xvf`. The proof and executable checks are in `ScalableExample/`.

A separate TSSOS/MOSEK Putinar diagnostic strictly certified PC-CC1 mode 1 at order 4 and PC-CC3 at order 2. The other tested conditions did not obtain strict statuses through order 4, despite their exact algebraic nonnegativity. This demonstrates why exact factorization and rational verification should remain the primary proof for this benchmark.

## Graph-indexed replacement benchmark

The two-node replacement benchmark has four distinct degree-2 functions of the form

```text
C_pq(x,y) = C0(x_p,y_q),
```

with mixed source/destination dependence. PC-CC1--3 hold exactly, PC-CC3 is non-vacuous, and the exact margin is again `475/3904`. Within a matched sparse coordinate-template class, one-node candidates fail PC-CC1 with exact residuals `-315`, `-240`, and `-52.5`.

This is the appropriate graph-advantage claim. It is deliberately limited to the stated template class and is independent of the negative corrected-platoon solver grid.

## Additional manuscript consistency findings

The submitted model defines `x_1` and `x_2` as velocities. Consequently, `x_2-x_1` is a relative velocity, not a physical inter-vehicle spacing. The revised paper should use “leader–follower velocity difference” unless a position/spacing state is added. The simple solver output is also affine even though it was found inside a degree-at-most-two template; template degree and realized polynomial degree should be reported separately.

## Remaining simulation work before resubmission

The following items remain:

1. Run the matched normalized-coordinate corrected-platoon experiment and retain a platoon certificate claim only if it passes every strict guardrail.
2. Record the exact MOSEK release, processor, memory, operating system, and expanded PSD cone dimensions.
3. Add a quantitative comparison against at least one alternative persistence, reachability, or infinite-horizon temporal verification method.
4. Integrate the exact scalable/graph-indexed example into the complete IEEE source and visually inspect the compiled PDF.

The exact scalable and graph-indexed benchmarks already resolve the major validity, non-vacuity, dimensionality, degree, relational-dependence, and graph-indexing concerns without relying on numerically marginal high-degree output.
