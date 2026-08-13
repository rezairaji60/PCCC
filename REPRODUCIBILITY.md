# Reproducibility protocol

**Lead author and repository maintainer:** Reza Iraji  
**Paper coauthors:** Felipe Galarza-Jimenez and Majid Zamani

## Evidence levels

This repository separates claims into three levels.

1. **Exact, solver-free evidence.** Rational-arithmetic proofs and deterministic regression tests establish the scalable and graph-indexed degree-2 certificates, the four-visit traces, and the exact PC-CC3 margin.
2. **Audited behavioral evidence.** Exact calculations establish the legacy platoon failure, the corrected four-visit platoon trajectory, and forward invariance. No corrected-platoon SOS certificate is claimed at this level.
3. **Licensed numerical synthesis.** MOSEK/TSSOS searches are accepted only with strict termination and primal-feasibility statuses, full-precision coefficients, sampled implication residuals, and explicit four-visit witness checks.

## One-command check

```bash
python scripts/run_all_checks.py
```

This command:

- runs all regression tests;
- compiles every Python source file;
- regenerates the audit JSON and trace CSV files in a temporary directory;
- compares regenerated artifacts byte-for-byte with committed results;
- verifies repository authorship and manifest metadata.

## Direct checks

```bash
python -m unittest discover -s tests -v
python scripts/platoon_audit.py --json results/platoon_audit.json
python scripts/export_trace_data.py --outdir results
julia ScalableExample/explicit_degree2_certificate.jl 8
julia GraphIndexedExample/explicit_graph_certificate.jl 8
```

The two explicit Julia checks use Julia Base only. Commercial software is not required for the main exact evidence.

## Licensed SOS checks

```bash
julia --project=. -e 'using Pkg; Pkg.instantiate()'
julia --project=. ComplexExample/pccc_onenode.jl
julia --project=. ComplexExample/pccc_twonode.jl
julia --project=. ScalableExample/sos_verify_degree2.jl
```

Do not report a numerical certificate unless all acceptance fields in the strict-search summary are satisfied. `SLOW_PROGRESS`, `ALMOST_OPTIMAL`, rounded coefficients, or a zero polynomial are not certificates.

## Reproduction boundary

The exact evidence in this repository has been rerun in the present environment. Julia/MOSEK synthesis has not been executed here because a licensed MOSEK installation is unavailable. That limitation is recorded in every reviewer-facing summary to prevent overstatement.
