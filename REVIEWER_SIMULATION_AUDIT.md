# LCSS reviewer simulation audit

**Lead author and repository maintainer:** Reza Iraji  
**Paper coauthors:** Felipe Galarza-Jimenez and Majid Zamani


This document records the computational audit of the submitted manuscript and the `HyConSys/PCCC` repository. It is deliberately conservative: only analytically proved statements or checks reproduced by the scripts in this branch are called verified.

## Executive finding

The degree-6/four-visit claim on the original `main` branch is not supported by the archived code and logs. The two complex-example scripts fix

```text
tau_s2 = tau_3a = tau_3b = 1
```

and classify `MOI.SLOW_PROGRESS` as success. The corresponding result files report `SLOW_PROGRESS` at every attempted degree; at degree 4 they return the zero polynomial. This is incompatible with the claimed repeated-visit certificate and must not be cited in a revised paper.

The reviewer observation about the unit multiplier is correct. With `tau_3a = 1`, the `C_pq(x0,y)` terms cancel in SOS-3. For nonnegative `tau_3b`, any pair of genuinely certified visits makes the remaining left-hand side strictly negative. A unit-multiplier program can therefore satisfy SOS-3 only vacuously on a repeated-visit instance.

## Findings and fixes

| Reviewer concern | Audit finding | Change in this branch |
|---|---|---|
| PC-CC3 is vacuous in the paper | Confirmed for the simple platoon | The simple case is labeled tutorial-only; the scalable benchmark exercises PC-CC3 non-vacuously. |
| Four-visit result should be in the paper | The legacy four-visit repository claim is not reproducible | A verified four-visit scalable benchmark and a corrected four-visit platoon configuration are documented. |
| Unit multipliers cannot certify repeated visits | Confirmed algebraically and by a regression test | `tau_3a = 1` is rejected by the platoon search preflight; the explicit benchmark uses `s3a = 0`, `s3b = 41/20`. |
| Current two-node certificates collapse to state-only functions | Confirmed in the submitted coefficients | The new degree-2 certificate contains the cross term `x_1 y_1` and is genuinely relational. No claim of graph advantage is made without a strict solver result. |
| State dimension is only two | Confirmed | `ScalableExample` supports any `n >= 2`; the recommended paper table reports `n = 4, 8, 16`. |
| Forward invariance of the platoon domain is missing | Confirmed omission | The exact mode-wise lower gap bounds `0.62` and `0.68`, together with component bounds, are derived and tested. |
| Solver times and problem sizes are missing | Confirmed | Strict search logs include degree, multipliers, termination/primal status, wall time, number of variables, and number of constraints. |
| Richer graphs increase cost through `|V|^3` SOS-3 constraints | Confirmed | The manuscript replacement text states this scaling and the scripts log one-node/two-node model sizes. |

## Audit of the legacy complex platoon sets

The legacy repository uses

```text
X0:  2.5 <= gap <= 3.0
Xvf: 1.0 <= gap <= 2.5
```

These sets touch at `gap = 2.5`; they do not generate four positive-time visits. Mode 1 minimizes the gap because it maximizes the follower velocity, and the gap map is increasing in the current gap and decreasing in the leader velocity. The exact minimum second-step gap is

```text
min gap(2) = 5,185,081 / 2,000,000 = 2.5925405 > 2.5,
```

attained at `x(0) = (3.5, 6)` under modes `(1,1)`. After two steps, the leader velocity is at most `80294/15625 = 5.138816`, below the threshold at which `gap >= 2.5` becomes forward invariant. Hence the legacy scenario has at most one positive-time visit to `Xvf`.

## Corrected four-visit platoon configuration

The audited non-vacuous platoon configuration is

```text
X0:  3.6 <= gap <= 3.8
Xvf: 3.2 <= gap <= 3.55
```

The sets are disjoint. The worst-case trajectory is mode 1 repeated from `x(0) = (2.4, 6)`. Its gaps are

| time | gap |
|---:|---:|
| 1 | 3.2552000000 |
| 2 | 3.2794996608 |
| 3 | 3.3991238844 |
| 4 | 3.5359885384 |
| 5 | 3.6654133881 |

Thus exactly four positive-time visits occur. Mode 1 minimizes the gap at every time, so all other switching sequences leave no later than this witness. Once the fifth-step gap is above `3.55`, the leader velocity is already below the exact invariant-region threshold, so no return is possible.

This corrected configuration is useful for testing synthesis, but this branch does **not** claim a verified platoon SOS certificate until a licensed run returns strict optimality and passes full-precision coefficient checks, deterministic implication samples, and the explicit four-visit witness checks.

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

SOS-3 has exact global margin

```text
475/3904 = 0.121670081967... > 0
```

on `X0 x Xvf x Xvf`. The proof and executable checks are in `ScalableExample/`.

## Additional manuscript consistency findings

The submitted model defines `x_1` and `x_2` as velocities. Consequently, `g(x)=x_2-x_1` is a relative velocity, not a physical inter-vehicle gap. The revised paper should use “leader–follower velocity difference” unless a position/spacing state is added. The simple solver output is also affine even though it was found inside a degree-at-most-two template; template degree and realized polynomial degree should be reported separately.

## Remaining simulation work before resubmission

The following items should not be claimed until they are actually produced:

1. A strict MOSEK certificate for the corrected platoon instance.
2. A solver-based claim of unrestricted one-node infeasibility; the present exact comparison is limited to matched sparse coordinate templates.
3. A quantitative comparison against at least one alternative persistence or infinite-horizon verification method on the same model.

The new two-node graph-indexed benchmark resolves the major validity, non-vacuity, dimensionality, degree, relational-dependence, and graph-indexing concerns. It also gives an exact graph advantage within a matched sparse coordinate-template class. A broader unrestricted one-node infeasibility study remains optional and must not be claimed without strict solver evidence.
