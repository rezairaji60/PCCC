# Path-Complete Closure Certificates (PC-CCs)

Reproducibility package for:

**Formal Verification of Switched Systems via Path-Complete Closure Certificates**

Authors:
- Reza Iraji
- Felipe Galarza-Jimenez
- Majid Zamani

## Purpose

This repository contains the reviewer-facing verification package for the revised manuscript.

The package focuses on reproducible evidence:

- exact benchmark simulations;
- explicit certificate verification;
- strict solver-status checks;
- reproducible scripts for all reported results.

## Important benchmark policy

The nonlinear platoon benchmark is preserved from the submitted case study:

- same dynamics;
- same switching modes;
- same state transformation;
- same finite-visit specification;
- same benchmark graph.

The repository separates verified results from exploratory solver attempts. Failed numerical searches are not used as certificates. Exploratory solver outputs and approximate numerical iterates are **not publication-grade certificates** and are not reported as verified results.

## Quick start

Install Julia dependencies:

```bash
julia --project=. -e "using Pkg; Pkg.instantiate()"
```

Run the verification scripts:

```bash
julia --project=. ComplexExample/verify_normalized_model.jl
python scripts/run_all_checks.py
```

## Acceptance policy

A numerical certificate is reported only when:

- termination status is `OPTIMAL`;
- primal status is `FEASIBLE_POINT`;
- coefficients are finite;
- independent residual checks pass.

`SLOW_PROGRESS` and approximate solver outputs are never reported as certificates.

## Repository organization

- `ComplexExample/` - audited platoon model and verification utilities.
- `GraphIndexedExample/` - graph-indexed certificate examples.
- `ScalableExample/` - scalable benchmark examples.
- `SimpleExample/` - tutorial/example material.
- `tests/` - reproducibility checks.
- `docs/` - manuscript support material.

## Authors

See `AUTHORS.md` and `CITATION.cff` for metadata.
