# Legacy simple-example result files

**Lead author and repository maintainer:** Reza Iraji  
**Paper coauthors:** Felipe Galarza-Jimenez and Majid Zamani

The original `S_pccc_*_results.txt` files are retained for provenance. They describe an introductory one-transition example in which PC-CC3 is vacuous. The returned one-node polynomial is affine even though the search template allowed degree at most two.

For reviewer-facing reproduction, use the revised `S_pccc_onenode.jl` and `S_pccc_twonode.jl`. They export full-precision coefficients only after JuMP reports both `OPTIMAL` termination and a `FEASIBLE_POINT`. They do not accept `SLOW_PROGRESS` or `ALMOST_OPTIMAL` as certificates.

The simple example is not used to demonstrate repeated visits or an advantage of a richer path-complete graph. Those claims are supported by `GraphIndexedExample/`.
