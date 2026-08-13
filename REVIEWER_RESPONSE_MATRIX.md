# Reviewer response matrix

**Lead author and repository maintainer:** Reza Iraji  
**Paper coauthors:** Felipe Galarza-Jimenez and Majid Zamani


This matrix covers every point in the decision letter and the three detailed reviews. “Implemented” means the supporting code or derivation is present in this branch. Manuscript edits are specified precisely but cannot be applied to the repository because the LaTeX source is not currently versioned there.

## Decision letter

| Issue | Current assessment | Required response | Status |
|---|---|---|---|
| Contribution appears to combine two known approaches | The equivalence theorem is real, but the introduction does not sharply separate persistence from safety/stability certificates | Reframe the contribution around relational transitive closure, well-founded descent, and arbitrary switching; add a direct comparison table | Manuscript edit required |
| Benefit of closure certificates is unclear | The current prose states expressiveness but does not show a property that a state-only barrier cannot encode | Explain that persistence permits finitely many visits and requires reasoning over pairs of reachable states; use the four-visit trace to make this operational | Text supplied in `MANUSCRIPT_SIMULATION_REPLACEMENT.md` |
| Simulations are unconvincing | Confirmed; the repository’s old complex result is unsupported | Remove the old degree-6 claim; include the verified scalable degree-2 example | Implemented |
| Convex program cannot certify repeated visits | Confirmed for `s^(3,a)=1` | State the cancellation explicitly; use non-unit fixed multipliers or alternating synthesis | Implemented and regression-tested |
| Forward invariance is not shown | Confirmed omission | Add exact component and gap bounds | Implemented |
| Theorem/SOS presentation and inconsistencies | Several comments remain in the attached source | Apply the targeted edits below | Manuscript edit required |

## Reviewer 1

| Comment | Assessment of attached source | Proposed change | Status |
|---|---|---|---|
| Explain why the approach is needed and not replaceable by alternatives | Still too general; no side-by-side property/certificate comparison | Add a table comparing common barriers, path-complete barriers, common closure certificates, and PC-CCs across safety, finite visits, switching, and relational memory | Required |
| Benchmark beyond 2D | Original case remains 2D | Add `n=4,8,16` scalable nonlinear runs with the same degree-2 certificate | Implemented |
| Compare to other methods | No quantitative comparison | At minimum compare against a state-only safety barrier, which is inapplicable because the witness enters `X_vf`; preferably add an LTL/falsification or reachability baseline | Required/high value |
| Graph and switched-system symbols are too similar | `\mathfrak G` and `\mathfrak S` remain visually similar | Rename the graph `G=(V,E,\Sigma)` and reserve `\mathcal S` for the system | Required |
| Theorem 1 proof is too long | The proof remains long, especially the contrapositive | Extract a short path-lifting lemma; move the finite-state necessity construction details to an appendix | Required |
| `f_e` is vague | `f_e` no longer appears in the attached source | Keep it removed; use only `f_\sigma` and explicitly defined word composition `f_\mathbf w` | Already fixed |
| Clarify uniqueness of finite paths | Current proof invokes all compatible paths and König’s lemma but should state nonuniqueness explicitly | Add: “The compatible path need not be unique; existence is sufficient. The finitely branching tree of all choices has an infinite branch.” | Required |
| SOS result should perhaps not be a corollary | The attached source still labels it a corollary | Rename it “Proposition (SOS sufficient conditions)” and say it is a computational sufficient condition, independent of Theorem 1 | Required |

## Reviewer 3

| Comment | Assessment | Proposed change | Status |
|---|---|---|---|
| Bring the non-vacuous four-visit example into the paper | Correct, but the old online example is invalid | Insert the scalable example and exact certificate directly in the paper; do not delegate essential evidence to GitHub | Implemented support material |
| Frame Theorem 1 so the certificate connects graph and dynamics | Current lead-in is close but still easy to misread | Insert the reviewer’s framing sentence immediately before the theorem | Required |
| Position within infinite-horizon temporal verification | Missing | State persistence as `F G \neg X_vf`; cite a standard model-checking text and representative infinite-state/hybrid LTL verification or falsification work | Required |
| Abstract grammar | Still broken | Replace with “where a polynomial PC-CC with an SOS-compatible template certifies persistence” | Required |

## Reviewer 5

| Comment | Assessment | Proposed change | Status |
|---|---|---|---|
| Unit-multiplier SOS-3 cancellation | Correct | Add a limitation remark and prohibit `s^(3,a)=1` for non-vacuous repeated visits; report actual multipliers | Implemented |
| Two-node certificates collapse and lose source-state dependence | Correct for submitted coefficients | Do not present them as evidence of graph advantage; new certificate includes `x_1y_1` | Implemented for relational dependence |
| Show one-node failure and richer-graph success | Addressed within a precisely stated sparse-template class | Include the exact two-node graph-indexed degree-2 construction and its matched one-node coordinate-template PC-CC1 counterexamples (`-315`, `-240`, `-52.5`); do not claim unrestricted one-node nonexistence | Implemented; broader solver comparison remains optional |
| Forward invariance | Correct bounds suggested by reviewer | Add `0.62` and `0.68` proof | Implemented |
| Does every persistent system admit some PC-CC? | Current Section III-C says no such completeness claim is made | Strengthen to: “Completeness of unrestricted PC-CCs for all persistent systems is not established here and remains open.” | Minor edit |
| `|V|^3` SOS-3 scaling | Not stated explicitly | Add exact constraint counts: `|E|` SOS-1, `|E||V|` SOS-2, `|V|^3` SOS-3, before domain multipliers | Required |
| Abstract grammar and subject-verb agreement | Both remain | Fix abstract; change “PC-CCs, which generalizes” to “PC-CCs, which generalize” or singularize | Required |
| Running header cut off | Must be checked on the compiled PDF | Shorten the running title or set an explicit IEEE running head and visually inspect every page | Required QA |
| Unused natural-number interval notation | Still present | Delete unused interval conventions and retain only notation actually referenced | Required |
| Missing parenthesis in PC-CC1 | The attached source appears to have corrected it | Keep the corrected display | Already fixed |
| Figure caption ambiguous about labels | Still potentially ambiguous, especially the `1,2` shorthand on one loop | Draw two parallel self-loops or state that the loop is shorthand for two edges; say each graph edge carries one symbol | Required |
| Solver times and problem sizes | Missing from paper | Use strict-search TSV fields and report both graph sizes | Implemented logging; values require licensed run |

## Additional consistency and reproducibility issues found in the audit

| Issue | Why it matters | Required change |
|---|---|---|
| `x_1` and `x_2` are defined as velocities, but `x_2-x_1` is repeatedly called an inter-vehicle gap | The quantity is a relative velocity, not a physical spacing; the current wording is dimensionally misleading | Rename it “leader–follower velocity difference” throughout, or augment the model with a position/spacing state before making distance-based claims |
| The paper says the returned simple certificate is quadratic, but the reported polynomial is affine | A degree-at-most-two search template can return a lower-degree solution | Report “quadratic template (degree at most two), with an affine realized certificate”; distinguish template degree from realized degree in the table |
| The original repository has no Julia project environment | Solver/package drift makes the numerical record hard to reproduce | Keep `Project.toml`; after the first licensed clean run, commit the generated `Manifest.toml` and solver version information |
| Legacy sets touch at velocity difference `2.5` | This obscures whether time-zero membership is counted and contributed to the four-visit misstatement | Use disjoint sets in the corrected scenario and report visit times explicitly, including whether `t=0` is counted |

## Recommended response posture

The response letter should acknowledge the invalid complex-example claim directly rather than defend it. The strongest correction is:

1. remove the unsupported degree-6 result and legacy logs from the evidentiary chain;
2. explain the unit-multiplier cancellation;
3. add the exact degree-2, dimension-scalable, non-vacuous example;
4. give the platoon invariance proof;
5. state clearly that the exact graph advantage is established only for the matched sparse-template comparison, while unrestricted one-node infeasibility and external-method benchmarking are not yet established.

This posture is more credible than presenting another numerically marginal high-degree polynomial.
