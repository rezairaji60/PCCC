# Changelog

**Lead author and repository maintainer:** Reza Iraji  
**Paper coauthors:** Felipe Galarza-Jimenez and Majid Zamani

## 0.2.2 — Normalized platoon search and licensed-run evidence

### Added

- An invertible normalized leader-gap platoon formulation with `a=x2/6`, `d=(x2-x1)/6`, and domain `0<=d<=a<=1`.
- A solver-free Julia equivalence check proving that the normalized and physical formulations generate the same two-mode dynamics and four-visit witness.
- `PCCC_COORDINATES=physical|normalized_gap` and `PCCC_MOSEK_LOG=0|1` controls.
- Separate normalized-output TSV and certificate paths so physical evidence is never overwritten.
- Licensed Windows/Julia/MOSEK run provenance and negative corrected-platoon search results in `SIMULATION_RESULTS.md`, `REPRODUCIBILITY.md`, and the machine-readable manifest.

### Corrected

- Replaced stale statements that Julia/MOSEK had not been executed.
- Updated package and citation metadata to version `0.2.2`.
- Clarified that physical-coordinate `x2-x1` is a leader-follower velocity difference, not a spacing distance.
- Clarified that increased Putinar order does not increase the unknown certificate degree.

### Current numerical conclusion

No strict corrected-platoon certificate was obtained in the tested physical-coordinate grids. The one-node and two-node matched degree-2, offset-1, `(1,0,2.05)` runs returned `SLOW_PROGRESS/NO_SOLUTION` with 4,989 and 23,292 JuMP variables, respectively. These are bounded negative computational results, not global nonexistence proofs.

## 0.2.1 — Reproducibility and controlled SOS-search tooling

### Corrected

- Made generated-evidence comparison portable across Windows CRLF and Unix LF checkouts.
- Sourced TSSOS from its upstream tagged repository so `Pkg.instantiate()` works when it is absent from Julia's General registry.
- Preserved DynamicPolynomials creation order for every TSSOS `add_psatz!` variable vector.
- Updated the reproducibility manifest and test guardrails to 28 tests.

### Added

- Condition-by-condition Putinar-order diagnostics for the exact scalable certificate.
- Configurable certificate-degree, Putinar-order-offset, and fixed-multiplier sweeps for the platoon search.
- The exact multiplier `tau_3b=41/20=2.05` in the default controlled search grid.
- Summary columns for actual SOS-1, SOS-2, and SOS-3 relaxation orders.
- CI smoke testing of strict-search configuration parsing.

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
- Twenty-eight regression tests and a one-command reproducibility checker.
- Reviewer audit, response matrix, manuscript snippets, result tables, and a reproducibility manifest.
- `CITATION.cff`, `AUTHORS.md`, and repository-wide `CODEOWNERS` attribution to Reza Iraji.

### Pending before resubmission

- A quantitative external-method comparison on the same benchmark.
- Integration of the supplied manuscript snippets into the authors' full IEEE source followed by visual PDF QA.
- Exact solver-version and hardware reporting for the licensed numerical runs.
