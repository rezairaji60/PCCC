# Legacy result files are not certificates

**Lead author and repository maintainer:** Reza Iraji  
**Paper coauthors:** Felipe Galarza-Jimenez and Majid Zamani


The files `pccc_onenode_results.txt` and `pccc_twonode_results.txt` were generated before the review audit. They are retained only to preserve provenance.

They must not be cited as successful SOS runs because:

- every attempted complex-example degree terminates with `SLOW_PROGRESS`;
- the degree-4 two-node output is the zero polynomial;
- the generating scripts used `tau_3a = 1`, which cancels the first certificate term in SOS-3 and is incompatible with genuinely repeated certified visits;
- coefficients were rounded before any independent residual validation.

New searches write to `ComplexExample/results/` and export a certificate only under strict `OPTIMAL` and `FEASIBLE_POINT` statuses with full-precision coefficient export, deterministic sampled implication checks, and explicit four-visit witness checks.
