# Reproducibility protocol

**Lead author and repository maintainer:** Reza Iraji  
**Paper coauthors:** Felipe Galarza-Jimenez and Majid Zamani

## Evidence levels

This repository separates claims into three levels.

1. **Exact, solver-free evidence.** Rational-arithmetic proofs and deterministic regression tests establish the scalable and graph-indexed degree-2 certificates, the four-visit traces, the exact PC-CC3 margin, and the normalized/physical platoon-coordinate equivalence.
2. **Audited behavioral evidence.** Exact calculations establish the legacy platoon failure, the corrected four-visit platoon trajectory, and forward invariance. No corrected-platoon SOS certificate is claimed at this level.
3. **Licensed numerical synthesis.** MOSEK/TSSOS searches are accepted only with strict termination and primal-feasibility statuses, full-precision coefficients, sampled implication residuals, and explicit four-visit witness checks.

## One-command check

```bash
python scripts/run_all_checks.py
```

This command:

- runs all 28 regression tests;
- compiles every Python source file;
- regenerates the audit JSON and trace CSV files in a temporary directory;
- compares regenerated textual content modulo platform newline representation;
- verifies repository authorship and manifest metadata.

## Direct exact checks

```bash
python -m unittest discover -s tests -v
python scripts/platoon_audit.py --json results/platoon_audit.json
python scripts/export_trace_data.py --outdir results
julia ScalableExample/explicit_degree2_certificate.jl 8
julia GraphIndexedExample/explicit_graph_certificate.jl 8
julia ComplexExample/verify_normalized_model.jl
```

These Julia checks use Julia Base only. Commercial software is not required for the main exact evidence.

## Julia project setup

```bash
julia --project=. -e 'using Pkg; Pkg.instantiate(); Pkg.status()'
```

The project sources TSSOS v1.5.2 from its upstream GitHub release. Julia 1.12 is used in CI.

## Licensed SOS checks

```bash
julia --project=. ComplexExample/pccc_onenode.jl
julia --project=. ComplexExample/pccc_twonode.jl
julia --project=. ScalableExample/sos_verify_degree2.jl
```

Do not report a numerical certificate unless all acceptance fields in the strict-search summary are satisfied. `SLOW_PROGRESS`, `ALMOST_OPTIMAL`, rounded coefficients, or a zero polynomial are not certificates.

## Controlled corrected-platoon experiments

The strict search supports:

```text
PCCC_DEGREES
PCCC_SOS_ORDER_OFFSETS
PCCC_MULTIPLIERS
PCCC_COORDINATES
PCCC_MOSEK_LOG
```

The default physical coordinates are `x=[follower velocity, leader velocity]`. The numerically scaled alternative is

```math
a=x_2/6,\qquad d=(x_2-x_1)/6,
```

with `0 <= d <= a <= 1`. Use `PCCC_COORDINATES=normalized_gap` to select it. The normalized and physical searches write to different TSV files.

A matched normalized PowerShell experiment is:

```powershell
$env:PCCC_COORDINATES = "normalized_gap"
$env:PCCC_DEGREES = "2"
$env:PCCC_SOS_ORDER_OFFSETS = "0,1"
$env:PCCC_MULTIPLIERS = "1,0,2.05"

julia --project=. ComplexExample/pccc_onenode.jl
julia --project=. ComplexExample/pccc_twonode.jl

Remove-Item Env:PCCC_COORDINATES
Remove-Item Env:PCCC_DEGREES
Remove-Item Env:PCCC_SOS_ORDER_OFFSETS
Remove-Item Env:PCCC_MULTIPLIERS
```

## Reproduced licensed-run boundary

Reza Iraji reproduced the strict search on Windows with Julia 1.12.6, TSSOS v1.5.2, MosekTools, and a licensed MOSEK installation.

The physical-coordinate search produced no accepted corrected-platoon certificate in the tested grids:

- degree-2 one-node minimum-order cases were infeasible or unresolved;
- degree-4 and degree-6 one-node cases were unresolved;
- all degree-2 two-node minimum-order cases were infeasible;
- the matched degree-2 `(1,0,2.05)` offset-1 cases were unresolved for both graphs.

The exact scalable and graph-indexed certificates remain valid independently of those negative platoon synthesis results. See `SIMULATION_RESULTS.md` for the full numerical record.

## Final manuscript reporting requirements

Before resubmission, record:

- exact MOSEK version;
- CPU, memory, and operating system;
- certificate degree and actual Putinar orders;
- multiplier tuple;
- wall time;
- JuMP variable count;
- top-level constraint/cone count and expanded PSD dimensions;
- termination, primal, and dual statuses;
- full-precision residuals and witness margins.
