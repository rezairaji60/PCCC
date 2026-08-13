# Reviewer response matrix

**Lead author and repository maintainer:** Reza Iraji  
**Paper coauthors:** Felipe Galarza-Jimenez and Majid Zamani

This matrix covers every point in the decision letter and the three detailed reviews. “Implemented” means the supporting code, derivation, or reproduced numerical record is present in the repository. Manuscript edits are specified precisely but still need to be integrated into the complete IEEE source.

## Decision letter

| Issue | Current assessment | Required response | Status |
|---|---|---|---|
| Contribution appears to combine two known approaches | The equivalence theorem is real, but the introduction does not sharply separate persistence from safety/stability certificates | Reframe the contribution around relational transitive closure, well-founded descent, and arbitrary switching; add a direct comparison table | Manuscript edit required |
| Benefit of closure certificates is unclear | The original prose stated expressiveness but did not operationalize finite revisits | Explain that persistence permits finitely many visits and requires reasoning over pairs of reachable states; use the exact four-visit trace | Text supplied in `MANUSCRIPT_SIMULATION_REPLACEMENT.md` |
| Simulations are unconvincing | Confirmed; the old complex result is unsupported | Remove the old degree-6 claim; include the exact scalable degree-2 example and the audited licensed-run record | Implemented |
| Convex program cannot certify repeated visits | Confirmed for `s^(3,a)=1` | State the cancellation explicitly; use non-unit multipliers; accept only strict solver statuses | Implemented and regression-tested |
| Forward invariance is not shown | Confirmed omission | Add exact component and velocity-difference bounds | Implemented |
| Theorem/SOS presentation and inconsistencies | Several comments remain in the manuscript source | Apply the targeted edits below | Manuscript edit required |

## Reviewer 1

| Comment | Assessment of attached source | Proposed change | Status |
|---|---|---|---|
| Explain why the approach is needed and not replaceable by alternatives | Still too general; no side-by-side property/certificate comparison | Add a table comparing common barriers, path-complete barriers, common closure certificates, and PC-CCs across safety, finite visits, switching, and relational memory | Required |
| Benchmark beyond 2D | Original case remains 2D | Add `n=4,8,16` scalable nonlinear runs with the same degree-2 certificate | Implemented |
| Compare to other methods | No quantitative external comparison | At minimum explain why an invariance barrier is inapplicable because the witness enters `X_vf`; preferably add an LTL/falsification or reachability runtime baseline | Required/high value |
| Graph and switched-system symbols are too similar | `\mathfrak G` and `\mathfrak S` remain visually similar | Rename the graph `G=(V,E,\Sigma)` and reserve `\mathcal S` for the system | Required |
| Theorem 1 proof is too long | The proof remains long, especially the contrapositive | Extract a short path-lifting lemma; move finite-state necessity details to an appendix | Required |
| `f_e` is vague | `f_e` no longer appears in the attached source | Keep it removed; use `f_\sigma` and defined word composition `f_\mathbf w` | Already fixed |
| Clarify uniqueness of finite paths | Nonuniqueness should be stated explicitly | Add: “The compatible path need not be unique; existence is sufficient. The finitely branching tree of all choices has an infinite branch.” | Required |
| SOS result should perhaps not be a corollary | The source still labels it a corollary | Rename it “Proposition (SOS sufficient conditions)” and state it is a computational sufficient condition | Required |

## Reviewer 3

| Comment | Assessment | Proposed change | Status |
|---|---|---|---|
| Bring the non-vacuous four-visit example into the paper | Correct, but the old online example is invalid | Insert the scalable example and exact certificate directly in the paper | Implemented support material |
| Frame Theorem 1 so the certificate connects graph and dynamics | Current lead-in remains easy to misread | Insert the reviewer’s framing sentence immediately before the theorem | Required |
| Position within infinite-horizon temporal verification | Missing | State persistence as `F G \neg X_vf`; cite standard model-checking and representative infinite-state/hybrid LTL work | Required |
| Abstract grammar | Still broken | Replace with “where a polynomial PC-CC with an SOS-compatible template certifies persistence” | Required |

## Reviewer 5

| Comment | Assessment | Proposed change | Status |
|---|---|---|---|
| Unit-multiplier SOS-3 cancellation | Correct | Prohibit `s^(3,a)=1` for non-vacuous repeated visits and report actual multipliers | Implemented |
| Two-node certificates collapse and lose source-state dependence | Correct for submitted coefficients | Do not present them as graph evidence; use the new certificate containing mixed source/destination terms | Implemented |
| Show one-node failure and richer-graph success | Established exactly within a matched sparse-template class, not by the corrected platoon solver grid | Include the exact two-node construction and one-node PC-CC1 counterexamples `-315`, `-240`, `-52.5`; report corrected-platoon negative runs separately | Implemented with bounded claim |
| Forward invariance | Reviewer’s suggested bounds are correct | Add `0.62` and `0.68` proof | Implemented |
| Does every persistent system admit some PC-CC? | No completeness theorem is established | State: “Completeness of unrestricted PC-CCs for all persistent systems is not established here and remains open.” | Minor edit |
| `|V|^3` SOS-3 scaling | Not explicit in submitted paper | Add counts `|E|`, `|E||V|`, and `|V|^3` before domain multipliers | Required |
| Abstract grammar and subject-verb agreement | Both remain | Fix abstract and “PC-CCs, which generalize” | Required |
| Running header cut off | Must be checked on compiled PDF | Shorten running title and visually inspect every page | Required QA |
| Unused natural-number interval notation | Still present | Delete unused interval conventions | Required |
| Missing parenthesis in PC-CC1 | Appears corrected | Keep corrected display | Already fixed |
| Figure caption ambiguous about labels | Still potentially ambiguous | Draw two parallel self-loops or explain shorthand; each edge carries one symbol | Required |
| Solver times and problem sizes | Missing from submitted paper | Report strict-search degree, actual Putinar orders, multiplier tuple, status, time, variables, top-level constraints, and expanded cone dimensions | Logging and licensed values implemented; expanded cone dimensions and hardware details pending |

## Reproduced licensed corrected-platoon results

| Configuration | Result | Interpretation |
|---|---|---|
| One node, degree 2, minimum Putinar order | Four tested tuples `INFEASIBLE`; two `SLOW_PROGRESS` | No strict candidate in tested grid |
| One node, degrees 4 and 6, minimum order | All `SLOW_PROGRESS` | Numerically unresolved; not evidence |
| Two nodes, degree 2, minimum order | All six tested tuples `INFEASIBLE` | No strict candidate in tested grid |
| One node, degree 2, offset 1, `(1,0,2.05)` | `SLOW_PROGRESS/NO_SOLUTION`, 4,989 variables | Rejected |
| Two nodes, degree 2, offset 1, `(1,0,2.05)` | `SLOW_PROGRESS/NO_SOLUTION`, 23,292 variables | Rejected |

These are bounded fixed-grid results, not unrestricted polynomial nonexistence proofs. The equivalent normalized leader-gap formulation is included to diagnose numerical scaling without changing certificate degree or mathematical content.

## Additional consistency and reproducibility issues found in the audit

| Issue | Why it matters | Required change |
|---|---|---|
| `x_1` and `x_2` are velocities, but `x_2-x_1` is called an inter-vehicle gap | It is a relative velocity, not a physical spacing | Rename it “leader–follower velocity difference,” or add a position/spacing state |
| The paper calls the simple certificate quadratic, but the realized polynomial is affine | Template degree and realized degree differ | Report “degree-at-most-two template with an affine realized certificate” |
| Solver/package drift | Reproducibility requires an environment record | Keep `Project.toml`, TSSOS source pinning, Julia version, and final MOSEK/hardware metadata |
| Legacy sets touch at velocity difference `2.5` | This obscures whether `t=0` is counted | Use disjoint corrected sets and list visit times explicitly |
| Physical-coordinate SDP is poorly conditioned at higher order | Large coefficients and domains may obscure feasibility | Use the exactly equivalent normalized leader-gap coordinates as a conditioning diagnostic; do not describe scaling as a different system |

## Recommended response posture

The response letter should acknowledge the invalid complex-example claim directly rather than defend it. The strongest correction is:

1. remove the unsupported degree-6 result and legacy logs from the evidentiary chain;
2. explain the unit-multiplier cancellation;
3. add the exact degree-2, dimension-scalable, non-vacuous example;
4. give the platoon invariance proof and corrected four-visit behavior;
5. report the licensed corrected-platoon search honestly as negative or unresolved within tested grids;
6. state that the exact graph advantage is established only for the matched sparse-template comparison;
7. avoid claiming unrestricted one-node infeasibility or solver superiority;
8. add an external-method comparison before resubmission if feasible.

This posture is more credible than presenting another numerically marginal high-degree polynomial.
