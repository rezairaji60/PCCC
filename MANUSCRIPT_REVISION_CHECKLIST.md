# Manuscript revision checklist

**Lead author and repository maintainer:** Reza Iraji  
**Paper coauthors:** Felipe Galarza-Jimenez and Majid Zamani

## Must complete before resubmission

- [ ] Replace the submitted case-study section with the exact four-visit graph-indexed benchmark or its concise version in `manuscript/SIMULATION_SECTION_REPLACEMENT.tex`.
- [ ] Remove every statement that the legacy platoon sets yielded a valid degree-6 four-visit certificate.
- [ ] State the actual fixed multipliers: `s2=1`, `s3a=0`, `s3b=41/20` for the exact benchmark.
- [ ] Include the exact PC-CC3 margin `475/3904` and the four visit times.
- [ ] Include the platoon forward-invariance bounds `0.62` and `0.68`.
- [ ] Describe `x2-x1` as a leader–follower velocity difference, not a physical spacing.
- [ ] Distinguish polynomial-template degree from realized polynomial degree.
- [ ] Add the theorem framing sentence and shorten the proof using the path-lifting lemma.
- [ ] Rename the SOS corollary as a proposition or computational sufficient condition.
- [ ] State the condition counts `|E|`, `|E||V|`, and `|V|^3`.
- [ ] Clarify that compatible graph paths need not be unique.
- [ ] Position persistence as the infinite-horizon property `FG not X_vf` and add primary references.
- [ ] Add a comparison table against common barriers, path-complete barriers, and common closure certificates.
- [ ] Fix the abstract grammar, subject–verb agreement, graph caption, running header, and unused notation.
- [ ] Report Julia 1.12.6, TSSOS 1.5.2, the exact MOSEK release, hardware, solver statuses, wall time, variables, top-level constraints, and expanded PSD cone dimensions for the retained licensed runs.
- [ ] State explicitly that the corrected-platoon physical-coordinate grids produced no strict certificate and that these bounded negative results are not global nonexistence proofs.
- [ ] Compile the complete IEEE source and visually inspect every page.

## Completed computational revision work

- [x] Re-audit the legacy platoon sets and remove the unsupported degree-6/four-visit result from the evidentiary chain.
- [x] Verify the corrected platoon has exactly four positive-time visits and prove forward invariance.
- [x] Run the corrected-platoon physical-coordinate one-node and two-node searches with a licensed MOSEK installation under strict acceptance criteria.
- [x] Record the negative/inconclusive physical-coordinate results, including the matched degree-2 offset-1 model sizes of 4,989 and 23,292 variables.
- [x] Reproduce the exact scalable and graph-indexed degree-2 certificates in Python and Julia.
- [x] Add an exactly equivalent normalized leader-gap formulation and a solver-free equivalence test.
- [x] Add strict status, full-precision residual, witness, authorship, package, and TSSOS variable-order guardrails.

## Strongly recommended

- [ ] Run the matched normalized-coordinate one-node and two-node degree-2 experiments before deciding whether the platoon should remain purely behavioral in the paper.
- [ ] Compare against at least one external infinite-horizon verification or reachability method on the same model.
- [ ] Commit the generated `Manifest.toml` after confirming it contains only reproducible cross-platform dependencies and no machine-specific paths.
- [ ] Ask every paper coauthor to review the revised claims and response letter before submission.
