# Verified simulation results

**Lead author and repository maintainer:** Reza Iraji  
**Paper coauthors:** Felipe Galarza-Jimenez and Majid Zamani

## Reproducibility environment

The final reviewer-facing checks were reproduced on Windows using Python 3.12, Julia 1.12.6, TSSOS v1.5.2, JuMP, MosekTools, and a licensed MOSEK installation. The exact MOSEK release number and hardware description should be captured before submission.

## Automated checks

```text
python scripts/run_all_checks.py
Ran 28 tests
OK
All PCCC repository checks passed.
```

`ComplexExample/verify_normalized_model.jl` independently confirms the normalized leader-gap coordinates and the four-visit witness.

## Four-visit nonlinear platoon: final verified result

The physical benchmark is unchanged:

- nonlinear two-car platoon dynamics;
- submitted two-node graph `(1,1,1)`, `(1,2,2)`, `(2,2,1)`, `(1,1,2)`;
- physical domain `0 <= x1 <= x2 <= 6`;
- initial velocity-difference band `[3.6,3.8]`;
- finite-visit velocity-difference band `[3.2,3.55]`.

The exact reachability reduction uses normalized coordinates

```math
a=x_2/6,\qquad d=(x_2-x_1)/6.
```

The low-`a` branch never reaches the finite-visit set, with exact separation margin `56/1875`. The potentially visiting initial rectangle

```math
R_0=[5/6,1]\times[3/5,19/30]
```

is mapped by both modes into the forward-invariant rectangle

```math
R_1=[5/6,67/75]\times[4069/7500,5/6].
```

Thus every reachable visit lies in

```math
T=R_1\cap X_{vf}=[5/6,67/75]\times[4069/7500,71/120].
```

The repeated-mode-1 witness from `x(0)=(2.4,6)` visits at times `1,2,3,4`; the physical velocity differences are

```text
3.2552
3.2794996608
3.399123884430082
3.5359885383919654
```

and the fifth-step value is `3.6654133881372535 > 3.55`.

### Explicit target-local ranked polynomial certificate

Define

```math
Z(a,d)=1-a+d,
```

```math
W_1(w)=Z(f_1(w)),\qquad W_2(w)=W_1(f_1(w)).
```

For shortest positive submitted-graph path lengths

```math
\ell_{11}=\ell_{12}=\ell_{21}=1,\qquad \ell_{22}=2,
```

use

```math
C_{p,q}(x,y)=Z(y)-W_{\ell_{pq}}(x).
```

Then `C11`, `C12`, `C21` have degree at most 2 and `C22` degree at most 4. Define the affine nonnegative rank on `T`

```math
R(a,d)=\frac{91/120-Z(a,d)}{19/1200}.
```

`ComplexExample/verify_target_local_ranked_pccc.jl` strictly verifies by SOS/Positivstellensatz:

- all four one-step graph-closure conditions;
- all eight target-local backward-propagation implications;
- rank nonnegativity on `T`;
- recurrent-node unit descent for both graph nodes.

Every nontrivial block terminates `OPTIMAL / FEASIBLE_POINT`. The largest reported block uses Putinar order 4, 8,156 JuMP variables, and 12 top-level constraint objects.

The four-visit non-vacuity check gives recurrent relation value `C11=0` on each consecutive visit transition and rank drops

```text
2.58403853473683
2.14404862004549
1.78776782997151
```

all strictly above the required unit decrease.

This is a strict SOS certificate for the target-local ranked path-complete persistence proposition. It is not labeled as the original PC-CC3 condition.

## Original PC-CC3: independent non-vacuous graph-indexed benchmark

The scalable graph-indexed benchmark remains the direct validation of the original PC-CC1--PC-CC3 framework.

- Tested dimensions: `n=3,4,8,16`.
- Four positive-time visits.
- Four distinct degree-2 relational certificates `C_pq(x,y)=C0(x_p,y_q)`.
- Fixed multipliers: `s2=1`, `s3a=0`, `s3b=41/20`.
- Exact original-PC-CC3 product-domain margin: `475/3904 = 0.121670081967... > 0`.
- Matched sparse one-node templates fail PC-CC1 with exact residuals `-315`, `-240`, and `-105/2`.

The comparison is limited to the matched sparse template class and is not a global one-node nonexistence claim.

## Legacy results policy

The previous degree-six/four-visit platoon claim is not used. The legacy implementation fixed `s^(3,a)=1`, which cancels the relevant closure term in SOS-3, and its archived solver runs did not meet the strict acceptance policy. Failed degree sweeps and CEGIS attempts remain development evidence only and are not reported as certificates.

## Acceptance policy

A numerical SOS result is reported only when JuMP returns both

```text
termination = OPTIMAL
primal      = FEASIBLE_POINT
```

and the independent witness/domain checks pass. `SLOW_PROGRESS`, `ALMOST_OPTIMAL`, `TIME_LIMIT`, and approximate incumbents are never treated as proofs.
