# Reviewer evidence index

**Lead author and repository maintainer:** Reza Iraji  
**Paper coauthors:** Felipe Galarza-Jimenez and Majid Zamani

This index connects each major review concern to a concrete, reproducible artifact.

| Review concern | Resolution | Primary evidence | Status |
|---|---|---|---|
| The contribution appears to glue together existing methods | The revision explains why persistence needs relational transitive-closure reasoning and why graph indexing handles arbitrary switching | `MANUSCRIPT_SIMULATION_REPLACEMENT.md`, `manuscript/THEOREM_AND_SOS_EDITS.tex` | Manuscript integration required |
| Benchmark is only two-dimensional | Exact nonlinear benchmarks are reported at dimensions 4, 8, and 16 | `ScalableExample/`, `GraphIndexedExample/`, `results/*progress.csv` | Verified |
| PC-CC3 is vacuous in the submitted example | The new witness has four positive-time visits and active strict descent | `ScalableExample/Scalable_CaseStudy.md`, `GraphIndexedExample/Graph_Indexed_CaseStudy.md` | Verified |
| The online degree-6/four-visit result is questionable | The legacy sets and logs are audited; the old claim is removed from the evidentiary chain | `REVIEWER_SIMULATION_AUDIT.md`, `ComplexExample/LEGACY_RESULTS_NOTICE.md` | Verified correction |
| Unit `s^{(3,a)}` cancels the PC-CC3 term | The cancellation is acknowledged, regression-tested, and blocked in strict search | `ComplexExample/platoon_model.jl`, `tests/test_simulations.py` | Verified |
| Two-node functions collapse to destination-only state functions | The new graph-indexed family has four distinct mixed source/destination polynomials | `GraphIndexedExample/` | Verified |
| Show graph benefit over one node | Three matched sparse one-node templates fail PC-CC1 with exact residuals while the two-node family succeeds | `GraphIndexedExample/Graph_Indexed_CaseStudy.md` | Verified within stated template class |
| Forward invariance is missing | Exact component and velocity-difference bounds are derived and tested | `scripts/platoon_audit.py`, `results/platoon_audit.json` | Verified |
| Solver times and model sizes are missing | Strict search records degree, actual Putinar orders, multipliers, time, variables, constraints, statuses, and residuals; licensed physical-coordinate values are summarized | `ComplexExample/strict_search.jl`, `SIMULATION_RESULTS.md`, `metadata/reproducibility_manifest.json` | Reproduced; expanded cone dimensions and hardware details pending |
| Poor numerical scaling may obscure the corrected platoon search | An equivalent normalized leader-gap model is implemented and checked against the physical dynamics | `ComplexExample/platoon_model.jl`, `ComplexExample/verify_normalized_model.jl`, `ComplexExample/Complex_CaseStudy.md` | Implemented; normalized licensed run pending |
| Richer graphs introduce `|V|^3` PC-CC3 conditions | Structural counts and scaling are stated | `SIMULATION_RESULTS.md`, `manuscript/THEOREM_AND_SOS_EDITS.tex` | Documented |
| Theorem statement/proof is easy to misread | A framing sentence and path-lifting lemma are supplied | `manuscript/THEOREM_AND_SOS_EDITS.tex` | Manuscript integration required |
| Persistence should be positioned as infinite-horizon temporal verification | The supplied abstract and theorem edits identify persistence as `FG not X_vf` and request appropriate citations | `manuscript/ABSTRACT_REPLACEMENT.tex`, `MANUSCRIPT_REVISION_CHECKLIST.md` | Citation integration required |

## Reproduced negative corrected-platoon evidence

The physical-coordinate licensed runs did not produce a strict certificate in the tested grids:

- one node, degree 2, minimum order: four `INFEASIBLE`, two `SLOW_PROGRESS`;
- one node, degrees 4 and 6, minimum order: all `SLOW_PROGRESS`;
- two nodes, degree 2, minimum order: all six `INFEASIBLE`;
- matched degree-2, offset-1, `(1,0,2.05)` runs: `SLOW_PROGRESS/NO_SOLUTION` for both graphs.

These results are reported to prevent cherry-picking and are not interpreted as global polynomial nonexistence proofs.

## Claims that remain intentionally limited

- The repository does not claim global nonexistence of every unrestricted one-node polynomial PC-CC.
- The repository does not claim a corrected-platoon SOS certificate without a strict accepted run.
- The repository does not claim that the corrected-platoon two-node graph outperforms one node.
- The repository does not yet provide a quantitative comparison with an external persistence/LTL verification tool.

These limits make the response more credible than defending numerically marginal or unsupported claims.
