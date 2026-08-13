# Audited multi-visit platoon case study

**Lead author and repository maintainer:** Reza Iraji  
**Paper coauthors:** Felipe Galarza-Jimenez and Majid Zamani

## Why the previous repository claim was removed

The earlier version used `2.5 <= gap <= 3.0` for the initial set and `1.0 <= gap <= 2.5` for the finite-visit set. Those sets do not generate four positive-time visits. The exact minimum second-step gap is `2.5925405`, after which `gap >= 2.5` is forward invariant. The archived degree-4/5/6 logs also use unit premise multipliers and terminate with `SLOW_PROGRESS`; they are not valid certificates.

## Corrected sets

The dynamics and state domain are unchanged:

```math
f_1(x)=\begin{bmatrix}0.01x_2+0.9x_1-0.02x_1^2\\2+0.8x_2-0.04x_2^2\end{bmatrix},\qquad
f_2(x)=\begin{bmatrix}0.9x_1-0.02x_1^2\\2+0.8x_2-0.04x_2^2\end{bmatrix},
```

```math
\mathcal X=\{x:0\le x_1\le6,\ 0\le x_2\le6,\ x_2\ge x_1\}.
```

Use the disjoint sets

```math
\mathcal X_0=\{x\in\mathcal X:3.6\le x_2-x_1\le3.8\},
```

```math
\mathcal X_{\rm vf}=\{x\in\mathcal X:3.2\le x_2-x_1\le3.55\}.
```

The all-mode-1 trajectory from `(2.4,6)` is the worst case and visits the finite-visit set at times 1--4. It leaves at time 5 and cannot return. See `scripts/platoon_audit.py` for the exact monotonicity argument and executable values.

## Forward invariance

The leader update is in `[2,5.36]`. The follower update is in `[0,4.74]` in mode 1 and `[0,4.68]` in mode 2. The next-step gaps satisfy

```math
f_{1,2}(x)-f_{1,1}(x)\ge0.62,\qquad
f_{2,2}(x)-f_{2,1}(x)\ge0.68
```

on `\mathcal X`, with both minima attained at `x_1=x_2=6`. Thus both modes preserve the domain.

## Strict SOS search

Run

```bash
julia --project=. ComplexExample/pccc_onenode.jl
julia --project=. ComplexExample/pccc_twonode.jl
```

The search deliberately rejects `tau_3a=1`. It accepts a certificate only under strict `OPTIMAL`/`FEASIBLE_POINT` statuses and then evaluates full-precision residuals at deterministic validation samples. Rounded coefficients are printed only after validation and are never used as evidence.

### Search controls

Three environment variables support controlled follow-up experiments:

- `PCCC_DEGREES`: comma-separated certificate degrees.
- `PCCC_SOS_ORDER_OFFSETS`: nonnegative offsets added to the minimum Putinar relaxation order for every SOS block.
- `PCCC_MULTIPLIERS`: semicolon-separated triples `tau_s2,tau_3a,tau_3b`.

For example, this PowerShell command keeps the PC-CC template at degree two, raises each Putinar order by one, and tests the exact scalable-example multiplier `tau_3b=41/20`:

```powershell
$env:PCCC_DEGREES = "2"
$env:PCCC_SOS_ORDER_OFFSETS = "1"
$env:PCCC_MULTIPLIERS = "1,0,2.05"
julia --project=. ComplexExample/pccc_twonode.jl
Remove-Item Env:PCCC_DEGREES,Env:PCCC_SOS_ORDER_OFFSETS,Env:PCCC_MULTIPLIERS
```

The output TSV records the certificate degree, order offset, actual SOS-1/SOS-2/SOS-3 orders, fixed multipliers, model size, solver statuses, sampled implication residuals, four-visit witness residuals, and strict acceptance decision.

A higher Putinar order should not be described as a higher-degree certificate: it enlarges the SOS representation while leaving the unknown PC-CC polynomial degree unchanged.

No corrected-platoon certificate is claimed without a successful licensed run. The dimension-scalable example provides the verified degree-2, non-vacuous result recommended for the revised paper.
