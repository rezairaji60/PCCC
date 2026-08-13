# Draft response language for the computational comments

**Lead author and repository maintainer:** Reza Iraji  
**Paper coauthors:** Felipe Galarza-Jimenez and Majid Zamani


## Decision letter and all reviewers: simulation example

We thank the editor and reviewers for identifying weaknesses in the original computational study. During revision we re-audited the repository and found that the previously reported degree-6 “four-visit” platoon result should not have been treated as a valid certificate. The archived runs used `s^{(3,a)}=1` and terminated with `SLOW_PROGRESS`; the degree-4 output was the zero polynomial. We have removed that claim rather than attempting to justify it.

We replaced it with a self-contained nonlinear benchmark of configurable state dimension. For dimensions 4, 8, and 16, the same sparse degree-2 relational certificate verifies a trajectory family with exactly four visits to the finite-visit set. PC-CC3 is non-vacuous, and the fixed multipliers are stated explicitly: `s^{(2)}=1`, `s^{(3,a)}=0`, and `s^{(3,b)}=41/20`. The SOS-3 polynomial has the exact positive margin `475/3904` over the full product domain. The certificate and proof are now included in the manuscript rather than delegated to the repository.

## Reviewer 5: unit-multiplier observation

The reviewer’s observation is correct. Setting `s^{(3,a)}=1` cancels the first occurrence of `C_{p,q}(x_0,y)` in SOS-3. With nonnegative `s^{(3,b)}`, the resulting condition cannot hold on a pair of genuinely certified visits because both remaining certificate values are nonnegative along compatible trajectory segments. We now state this limitation explicitly, reject that multiplier configuration in the synthesis code, and never interpret `SLOW_PROGRESS` or rounded coefficients as a certificate.

## Reviewer 5: relational dependence and graph structure

We agree that the submitted two-node solution collapsed to destination-indexed state-only functions and therefore did not demonstrate either the relational mechanism or a graph advantage. The replacement two-node benchmark uses four symbolically distinct functions `C_{p,q}(x,y)=C_0(x_p,y_q)`, each containing a mixed source/destination term. For the same sparse degree-2 coordinate template, fixed one-node choices based on coordinate 1, coordinate 2, or their average violate PC-CC1 with exact residuals `-315`, `-240`, and `-52.5`, whereas the graph-indexed family satisfies PC-CC1--3 exactly. We state this as a matched-template comparison and do not claim that every unrestricted one-node polynomial certificate fails.

## Reviewer 5: forward invariance

We added an explicit invariance check. The leader update belongs to `[2,5.36]`; the follower update belongs to `[0,4.74]` in mode 1 and `[0,4.68]` in mode 2. The post-transition gap is minimized at `x_1=x_2=6`, giving lower bounds `0.62` and `0.68`, respectively. Hence both modes map the platoon domain into itself.

## Reviewer 1: dimension and benchmarking

The revised main example is parameterized by the state dimension and is reported for dimensions 4, 8, and 16. Its certificate remains degree 2 with five nonzero monomials. We also clarify the qualitative baseline: a safety barrier proving invariance of the complement of the finite-visit set cannot certify this benchmark because the exhibited executions intentionally enter the set four times. The PC-CC instead proves the infinite-horizon persistence property `F G \neg X_{\mathrm{vf}}` by combining transitive reachability with a well-founded descent condition.

## Reviewer 3: self-containment

We agree. The complete four-visit construction, certificate, fixed multipliers, and exact margin are now in the paper. The repository is used only for reproducibility tests and solver scripts, not as the sole location of a core result.

## Additional terminology correction

During the audit we also corrected two inconsistencies not explicitly raised in the reviews. Since the platoon states are velocities, `x_2-x_1` is now called the leader–follower velocity difference rather than an inter-vehicle distance. We also distinguish the degree-at-most-two search template from the affine polynomial returned in the simple case.
