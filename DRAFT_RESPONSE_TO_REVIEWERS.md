# Draft response language for the computational comments

**Lead author and repository maintainer:** Reza Iraji  
**Paper coauthors:** Felipe Galarza-Jimenez and Majid Zamani

## Decision letter and all reviewers: simulation example

We thank the editor and reviewers for identifying weaknesses in the original computational study. During revision we re-audited the repository and found that the previously reported degree-6 “four-visit” platoon result should not have been treated as a valid certificate. The archived runs used `s^{(3,a)}=1` and terminated with `SLOW_PROGRESS`; the degree-4 output was the zero polynomial. We have removed that claim rather than attempting to justify it.

We replaced it with a self-contained nonlinear benchmark of configurable state dimension. For dimensions 4, 8, and 16, the same sparse degree-2 relational certificate verifies a trajectory family with exactly four visits to the finite-visit set. PC-CC3 is non-vacuous, and the fixed multipliers are stated explicitly: `s^{(2)}=1`, `s^{(3,a)}=0`, and `s^{(3,b)}=41/20`. The PC-CC3 polynomial has the exact positive margin `475/3904` over the full product domain. The certificate and proof are now included in the manuscript rather than delegated to the repository.

## Corrected platoon and licensed synthesis audit

We retained the platoon as a motivating physical example, corrected its sets, and proved forward invariance. The corrected instance has exactly four positive-time visits under the worst-case mode-1 execution.

We also reran the synthesis programs with a licensed MOSEK installation under strict acceptance criteria. The tested physical-coordinate degree-2 one-node models were either infeasible or numerically unresolved. All six tested degree-2 two-node minimum-order models were infeasible. A matched higher-order Putinar experiment with certificate degree two and multiplier tuple `(1,0,2.05)` returned `SLOW_PROGRESS/NO_SOLUTION` for both graphs, using 4,989 variables for one node and 23,292 variables for two nodes. We therefore make no corrected-platoon certificate claim and do not present these negative fixed-grid results as a global nonexistence proof.

To distinguish numerical scaling from relaxation infeasibility, we added the equivalent normalized coordinates `a=x_2/6`, `d=(x_2-x_1)/6`, with `0<=d<=a<=1`. A solver-free check proves that this affine transformation reproduces both modes and the four-visit witness exactly. The normalized formulation is a conditioning experiment and does not alter the PC-CC degree, graph, inequalities, or property.

## Reviewer 5: unit-multiplier observation

The reviewer’s observation is correct. Setting `s^{(3,a)}=1` cancels the first occurrence of `C_{p,q}(x_0,y)` in PC-CC3. With nonnegative `s^{(3,b)}`, the resulting condition cannot hold on a pair of genuinely certified visits because both remaining certificate values are nonnegative along compatible trajectory segments. We now state this limitation explicitly, reject that multiplier configuration in the synthesis code, and never interpret `SLOW_PROGRESS` or rounded coefficients as a certificate.

## Reviewer 5: relational dependence and graph structure

We agree that the submitted two-node solution collapsed to destination-indexed state-only functions and therefore did not demonstrate either the relational mechanism or a graph advantage. The replacement two-node benchmark uses four symbolically distinct functions `C_{p,q}(x,y)=C_0(x_p,y_q)`, each containing a mixed source/destination term. For the same sparse degree-2 coordinate template, fixed one-node choices based on coordinate 1, coordinate 2, or their average violate PC-CC1 with exact residuals `-315`, `-240`, and `-52.5`, whereas the graph-indexed family satisfies PC-CC1--3 exactly. We state this as a matched-template comparison and do not claim that every unrestricted one-node polynomial certificate fails.

The corrected-platoon numerical comparison is reported separately and conservatively: under the tested fixed multipliers and Putinar orders, neither graph produced a strict degree-2 certificate. We do not use that experiment to claim a graph advantage.

## Reviewer 5: forward invariance

We added an explicit invariance check. The leader update belongs to `[2,5.36]`; the follower update belongs to `[0,4.74]` in mode 1 and `[0,4.68]` in mode 2. The post-transition leader–follower velocity difference is minimized at `x_1=x_2=6`, giving lower bounds `0.62` and `0.68`, respectively. Hence both modes map the platoon domain into itself.

## Reviewer 5: solver status, time, and model size

The revised repository records certificate degree, actual Putinar orders, fixed multipliers, termination/primal/dual status, wall time, JuMP variable count, top-level constraint count, sampled implication residuals, four-visit witness residuals, and strict acceptance. Only `OPTIMAL` plus `FEASIBLE_POINT` may produce an exported certificate.

We will report the exact MOSEK release, processor, and memory configuration in the final manuscript. We will also distinguish JuMP top-level constraint objects from expanded scalar equalities and PSD cone dimensions.

## Reviewer 1: dimension and benchmarking

The revised main example is parameterized by the state dimension and is reported for dimensions 4, 8, and 16. Its certificate remains degree 2 with five nonzero monomials. We also clarify the qualitative baseline: a safety barrier proving invariance of the complement of the finite-visit set cannot certify this benchmark because the exhibited executions intentionally enter the set four times. The PC-CC instead proves the infinite-horizon persistence property `F G \neg X_{\mathrm{vf}}` by combining transitive reachability with a well-founded descent condition.

A quantitative comparison against an external infinite-horizon verification, reachability, or temporal-logic method remains to be completed before resubmission and is not claimed in the present revision package.

## Reviewer 3: self-containment

We agree. The complete four-visit construction, certificate, fixed multipliers, and exact margin are now in the paper. The repository is used for reproducibility tests and solver scripts, not as the sole location of a core result.

## Additional terminology correction

During the audit we also corrected two inconsistencies not explicitly raised in the reviews. Since the platoon states are velocities, `x_2-x_1` is now called the leader–follower velocity difference rather than an inter-vehicle distance. We also distinguish the degree-at-most-two search template from the affine polynomial returned in the simple case.
