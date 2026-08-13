# Audited multi-visit platoon case study

**Lead author and repository maintainer:** Reza Iraji  
**Paper coauthors:** Felipe Galarza-Jimenez and Majid Zamani

## Why the previous repository claim was removed

The earlier version used `2.5 <= x2-x1 <= 3.0` for the initial set and `1.0 <= x2-x1 <= 2.5` for the finite-visit set. Those sets do not generate four positive-time visits. The exact minimum second-step leader-follower velocity difference is `2.5925405`, after which `x2-x1 >= 2.5` is forward invariant. The archived degree-4/5/6 logs also use unit premise multipliers and terminate with `SLOW_PROGRESS`; they are not valid certificates.

## Physical-coordinate model

The state is `x=[x1,x2]`, where `x1` and `x2` are follower and leader velocities. Therefore `x2-x1` is a velocity difference, not a physical spacing distance.

```math
f_1(x)=\begin{bmatrix}0.01x_2+0.9x_1-0.02x_1^2\\2+0.8x_2-0.04x_2^2\end{bmatrix},\qquad
f_2(x)=\begin{bmatrix}0.9x_1-0.02x_1^2\\2+0.8x_2-0.04x_2^2\end{bmatrix}.
```

```math
\mathcal X=\{x:0\le x_1\le6,\ 0\le x_2\le6,\ x_2\ge x_1\}.
```

The corrected disjoint sets are

```math
\mathcal X_0=\{x\in\mathcal X:3.6\le x_2-x_1\le3.8\},
```

```math
\mathcal X_{\rm vf}=\{x\in\mathcal X:3.2\le x_2-x_1\le3.55\}.
```

The all-mode-1 trajectory from `(2.4,6)` visits the finite-visit set at times 1--4. It leaves at time 5 and cannot return. See `scripts/platoon_audit.py` for the exact monotonicity argument and executable values.

## Forward invariance

The leader update is in `[2,5.36]`. The follower update is in `[0,4.74]` in mode 1 and `[0,4.68]` in mode 2. The next-step velocity differences satisfy

```math
f_{1,2}(x)-f_{1,1}(x)\ge0.62,\qquad
f_{2,2}(x)-f_{2,1}(x)\ge0.68
```

on `\mathcal X`, with both minima attained at `x_1=x_2=6`. Thus both modes preserve the state domain.

## Equivalent normalized leader-gap coordinates

For numerical conditioning, define

```math
a=x_2/6,\qquad d=(x_2-x_1)/6.
```

The normalized state is `w=[a,d]` with

```math
0\le d\le a\le1.
```

The dynamics are

```math
a^+=\frac13+\frac45a-\frac6{25}a^2,
```

```math
d_2^+=\frac13-\frac1{10}a-\frac3{25}a^2+\frac9{10}d-\frac6{25}ad+\frac3{25}d^2,
```

```math
d_1^+=d_2^+-\frac1{100}a.
```

The normalized sets are

```math
\frac35\le d\le\frac{19}{30}
```

and

```math
\frac8{15}\le d\le\frac{71}{120}.
```

This is an invertible affine coordinate change. It does not change the system, certificate degree, graph, PC-CC inequalities, visit count, or safety claim. Run the solver-free equivalence check with

```bash
julia ComplexExample/verify_normalized_model.jl
```

## Strict SOS search interface

The default search uses physical coordinates:

```bash
julia --project=. ComplexExample/pccc_onenode.jl
julia --project=. ComplexExample/pccc_twonode.jl
```

The normalized formulation is selected with `PCCC_COORDINATES=normalized_gap`. For example, on PowerShell:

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

Normalized outputs are written separately as

```text
ComplexExample/results/platoon_onenode_normalized_gap_summary.tsv
ComplexExample/results/platoon_twonode_normalized_gap_summary.tsv
```

Optional controls are:

- `PCCC_DEGREES`: unknown certificate degree, for example `2` or `2,4`;
- `PCCC_SOS_ORDER_OFFSETS`: additional Putinar order beyond the minimum admissible order;
- `PCCC_MULTIPLIERS`: semicolon-separated fixed tuples `s2,s3a,s3b`;
- `PCCC_COORDINATES`: `physical` or `normalized_gap`;
- `PCCC_MOSEK_LOG=1`: show the MOSEK log for diagnosis.

The search deliberately rejects `s3a=1`. It accepts a certificate only under strict `OPTIMAL`/`FEASIBLE_POINT` statuses and then evaluates full-precision residuals at deterministic validation samples and on the explicit four-visit witness. Rounded coefficients and `SLOW_PROGRESS` runs are never used as evidence.

## Licensed search results to date

The physical-coordinate runs reproduced by Reza Iraji found no strict corrected-platoon certificate:

- one node, degree 2, minimum Putinar order: mostly `INFEASIBLE`, with two `SLOW_PROGRESS` cases;
- one node, degrees 4 and 6, minimum Putinar order: `SLOW_PROGRESS` only;
- two nodes, degree 2, minimum Putinar order: all six tested multiplier tuples `INFEASIBLE`;
- matched tuple `(1,0,2.05)` with one extra Putinar order: both one-node and two-node runs `SLOW_PROGRESS/NO_SOLUTION`.

The matched offset-1 model sizes were 4,989 JuMP variables for one node and 23,292 for two nodes. These are negative computational results for the tested formulations, not global nonexistence proofs.

No corrected-platoon certificate is claimed without a successful strict run. The exact scalable and graph-indexed examples provide the verified degree-2, non-vacuous results recommended for the revised paper.
