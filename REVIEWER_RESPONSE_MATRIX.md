# Reviewer response matrix

**Lead author and repository maintainer:** Reza Iraji  
**Paper coauthors:** Felipe Galarza-Jimenez and Majid Zamani

This matrix reflects the final reviewer-facing evidence after the strict four-visit platoon SOS verification. “Verified” means the supporting derivation/code exists and every numerical SOS block used for the claim meets the strict `OPTIMAL / FEASIBLE_POINT` policy.

## Decision letter

| Issue | Final resolution | Status |
|---|---|---|
| Contribution appears to combine two known approaches | Reframe around graph-indexed relational closure for persistence, retain original PC-CC theorem, and add a minimal target-local ranked sufficient proposition motivated by the repeated-visit platoon | Manuscript integration required |
| Benefit of closure certificates is unclear | Four actual finite-set visits are now certified on the submitted platoon graph; the scalable benchmark separately exercises original PC-CC3 non-vacuously | Verified |
| Simulations are unconvincing | Replace the unsupported degree-6 claim with a strict four-visit platoon SOS certificate and the exact scalable original-PC-CC3 benchmark | Verified |
| Convex program cannot certify repeated visits | Agree that the submitted unit-multiplier SOS-3 instance was invalid; the corrected platoon uses premise-preserving target-local SOS implications plus SOS-R, while the scalable benchmark uses valid non-unit original-PC-CC3 multipliers | Verified correction |
| Forward invariance is not shown | Exact reachable-set reduction and forward-invariant rectangle are included | Verified |
| Theorem/SOS presentation and inconsistencies | Add path-lifting lemma, rename the direct SOS result as a proposition, and distinguish original PC-CC3 from the ranked extension | Manuscript integration required |

## Reviewer 1

| Comment | Final response | Status |
|---|---|---|
| Explain why the approach is needed and not replaceable by alternatives | Add a concise comparison table: invariance barriers exclude entry, whereas persistence permits finitely many visits and therefore needs relational/recurrent reasoning | Required manuscript edit |
| Benchmark beyond 2D | Add scalable graph-indexed examples at `n=4,8,16`, all with four visits and degree-2 certificates | Verified |
| Compare to other methods | Explain structurally why a safety barrier cannot certify a trace that enters `X_vf`; avoid fabricating runtime comparisons | Required manuscript edit |
| Graph and switched-system symbols are too similar | Rename graph notation to `G=(V,E,\Sigma)` and reserve `\mathcal S` for the switched system | Required manuscript edit |
| Theorem 1 proof is too long | Use the path-lifting lemma and shorten repeated path-existence arguments | Support text ready |
| Clarify uniqueness of finite paths | State explicitly that a compatible graph path need not be unique; existence is sufficient | Support text ready |
| SOS result should perhaps not be a corollary | Rename it “Proposition (SOS sufficient conditions for PC-CCs)” | Support text ready |

## Reviewer 3

| Comment | Final response | Status |
|---|---|---|
| Bring a genuinely non-vacuous repeated-visit example into the paper | The nonlinear platoon now has four verified visits with an active recurrent SOS mechanism; the scalable example additionally exercises original PC-CC3 non-vacuously | Verified |
| Frame Theorem 1 so the certificate connects graph and dynamics | Insert framing sentence immediately before the theorem | Support text ready |
| Position within infinite-horizon temporal verification | State persistence as `F G \neg X_vf` and add standard temporal-verification references | Required manuscript edit |
| Abstract grammar | Rewrite abstract after final page-constrained manuscript integration | Required manuscript edit |

## Reviewer 5

| Comment | Final response | Status |
|---|---|---|
| Unit-multiplier SOS-3 cancellation | Explicitly acknowledge that `s^(3,a)=1` cancels the relevant closure term and remove the unsupported degree-6 claim | Verified correction |
| Two-node certificates collapse and lose source-state dependence | The final platoon construction is graph-indexed and source-dependent through `W_{\ell_{pq}}(x)`; the scalable benchmark has four distinct mixed source/destination degree-2 polynomials | Verified |
| Show one-node failure and richer-graph success | Use the exact scalable matched sparse-template comparison with residuals `-315`, `-240`, and `-52.5`; state the bounded nature of the claim | Verified |
| Forward invariance | Add the exact low-branch separation, `R0 -> R1`, and `R1` invariance argument | Verified |
| Does every persistent system admit some PC-CC? | Do not claim unrestricted completeness; state the limitation explicitly | Required manuscript edit |
| `|V|^3` SOS-3 scaling | Report direct original-PC-CC counts and contrast with the target-local ranked formulation’s `|E| + |E||V| + |V|` block structure | Support text ready |
| Abstract grammar and subject-verb agreement | Fix globally during manuscript pass | Required manuscript edit |
| Running header cut off | Inspect compiled PDF page-by-page after integration | Required QA |
| Unused natural-number interval notation | Delete unused notation | Required manuscript edit |
| Figure caption ambiguous about labels | Clarify that each edge carries a single symbol; preserve submitted graph topology | Required manuscript edit |
| Solver times and problem sizes | Platoon verifier reports order, degree, status, time, JuMP variables, and top-level constraints for every block; largest block is order 4 with 8,156 variables | Verified; hardware/MOSEK version still to record |

## Final four-visit platoon evidence

Physical benchmark: unchanged nonlinear plant, physical state domain, `X0`, `Xvf`, and submitted two-node graph.

Exact reachability facts:

- low-`a` branch has zero visits with margin `56/1875`;
- high branch `R0 -> R1`;
- `R1` is forward invariant;
- every reachable visit lies in `T = R1 \cap Xvf`;
- witness visit times are exactly `1,2,3,4`.

Explicit certificate:

```math
Z(a,d)=1-a+d,
```

```math
C_{p,q}(x,y)=Z(y)-W_{\ell_{pq}}(x),
```

with shortest positive graph-path lengths

```math
\ell_{11}=\ell_{12}=\ell_{21}=1,\qquad \ell_{22}=2,
```

and affine rank

```math
R(a,d)=\frac{91/120-Z(a,d)}{19/1200}.
```

Strict SOS verification:

- 4/4 target-local PC1 blocks certified;
- 8/8 target-local PC2 blocks certified;
- rank nonnegativity certified;
- 2/2 SOS-R recurrent-node descent blocks certified;
- every nontrivial block `OPTIMAL / FEASIBLE_POINT`;
- four-visit rank drops approximately `2.5840`, `2.1440`, `1.7878`.

The ranked formulation is a separate sufficient proposition and must not be described as original PC-CC3.

## Direct original-PC-CC3 evidence

The scalable graph-indexed benchmark remains the clean direct validation of the original PC-CC1--PC-CC3 framework:

- dimensions `n=3,4,8,16`;
- four positive-time visits;
- four distinct degree-2 relational certificates;
- exact original-PC-CC3 margin `475/3904 > 0`;
- matched sparse one-node PC-CC1 failures `-315`, `-240`, `-52.5`.

## Recommended response posture

1. Thank the reviewers for identifying the unsupported submitted degree-6 instance and explicitly concede the unit-multiplier cancellation.
2. State that the invalid numerical claim was removed rather than defended.
3. Present the corrected four-visit platoon result: same plant, physical sets, and submitted graph; explicit degree-2/4 graph-indexed closure family; affine rank; strict SOS verification.
4. Clearly identify the ranked condition as a new sufficient extension, not as PC-CC3.
5. Use the scalable graph-indexed example to answer the request for a direct non-vacuous original-PC-CC3 experiment and higher-dimensional evidence.
6. Keep all graph-benefit and nonexistence claims explicitly limited to the tested/matched template classes.
7. Report strict solver statuses and reproducibility metadata, and do not cite failed exploratory runs as certificates.
