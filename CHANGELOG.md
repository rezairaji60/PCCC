# Changelog

**Lead author and repository maintainer:** Reza Iraji  
**Paper coauthors:** Felipe Galarza-Jimenez and Majid Zamani

## 0.2.0 — LCSS reviewer simulation overhaul

### Corrected

- Removed the unsupported evidentiary status of the legacy degree-6/four-visit platoon claim.
- Proved that the legacy platoon sets permit at most one positive-time visit.
- Added the missing forward-invariance proof for both platoon modes.
- Replaced permissive solver-status handling with strict `OPTIMAL` and `FEASIBLE_POINT` requirements.
- Rejected the `s^{(3,a)}=1` repeated-visit multiplier configuration because it cancels the first PC-CC3 certificate term.
- Distinguished a degree-at-most-two template from the affine polynomial realized in the simple example.
- Corrected “inter-vehicle gap” to “leader–follower velocity difference” when the states are velocities.

### Added

- An exact four-visit, degree-2, dimension-scalable nonlinear benchmark.
- A two-node graph-indexed benchmark with four distinct relational certificates.
- Exact matched-template one-node counterexamples for the graph-indexed benchmark.
- Twenty-five regression tests and a one-command reproducibility checker.
- Reviewer audit, response matrix, manuscript snippets, result tables, and a reproducibility manifest.
- `CITATION.cff`, `AUTHORS.md`, and repository-wide `CODEOWNERS` attribution to Reza Iraji.

### Pending before resubmission

- A licensed strict MOSEK run for the corrected platoon synthesis challenge.
- A quantitative external-method comparison on the same benchmark.
- Integration of the supplied manuscript snippets into the authors' full IEEE source followed by visual PDF QA.
