# Result provenance

**Lead author and repository maintainer:** Reza Iraji  
**Paper coauthors:** Felipe Galarza-Jimenez and Majid Zamani


Generated analytical results belong in this directory. Run:

```bash
python scripts/platoon_audit.py --json results/platoon_audit.json
```

The `ComplexExample/*_results.txt` files on the original `main` branch are legacy solver logs. They contain `SLOW_PROGRESS` statuses and, at degree 4, zero polynomials. They are not accepted as certificates and should not be quoted in the revised manuscript.

Strict MOSEK runs write new TSV summaries and full-precision certificates under `ComplexExample/results/`. Those generated files should be committed only after independent review of statuses, residuals, and certificate data.

Trace CSV files for plotting are regenerated with `python scripts/export_trace_data.py`.

- `graph_indexed_progress.csv`: exact slow trace for the two-node graph-indexed benchmark, including the four-visit indicator and `C_11(x_0,y)`.

