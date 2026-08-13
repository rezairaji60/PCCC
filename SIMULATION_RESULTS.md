# Verified simulation results

**Lead author and repository maintainer:** Reza Iraji  
**Paper coauthors:** Felipe Galarza-Jimenez and Majid Zamani


## Automated checks

The branch contains 25 regression tests covering the legacy platoon claim, the corrected platoon behavior, domain invariance, the scalable benchmark, the explicit certificate, non-vacuous PC-CC3, and solver-status guardrails.

```text
python -m unittest discover -s tests -v
Ran 25 tests
OK
```

## Legacy complex-example audit

- Exact minimum second-step gap: `5185081/2000000 = 2.5925405`.
- Legacy finite-visit upper bound: `2.5`.
- Maximum positive-time visits: one.
- All archived complex-example solver runs: `SLOW_PROGRESS`; degree 4 returns zero polynomials.
- Conclusion: remove the degree-6/four-visit claim from the paper.

## Corrected platoon behavior

- Initial gap set: `[3.6,3.8]`.
- Finite-visit gap set: `[3.2,3.55]`.
- Worst-case witness: `x(0)=(2.4,6)`, repeated mode 1.
- Positive-time visit gaps: `3.2552`, `3.2794996608`, `3.399123884430082`, `3.5359885383919654`.
- Fifth-step gap: `3.6654133881372535`; no return follows.
- Forward-invariance gap margins: `0.62` in mode 1 and `0.68` in mode 2.
- Certificate status: behavioral instance verified; SOS synthesis not claimed without a strict licensed run.

## Scalable nonlinear benchmark

- Tested dimensions: `n=2,4,8,16`.
- Maximum visits: four.
- Certificate degree: two.
- Nonzero certificate monomials: five.
- Relational term: `500 x_1 y_1`.
- Fixed multipliers: `s2=1`, `s3a=0`, `s3b=41/20`.
- Exact SOS-3 product-domain margin: `475/3904 = 0.121670081967...`.

The same certificate works for every state dimension because it depends on the progress coordinate while the nonlinear dynamics couple that coordinate to all remaining states.

## Two-node graph-indexed benchmark

- Tested dimensions: `n=3,4,8,16`.
- Graph edges: `(1,1,1)`, `(1,1,2)`, `(1,2,2)`, `(2,2,1)`.
- Four symbolically distinct degree-2 certificates: `C_pq(x,y)=C0(x_p,y_q)`.
- PC-CC3 is non-vacuous with the same exact margin `475/3904`.
- Matched one-node fixed-coordinate templates fail PC-CC1 with exact residuals `-315` and `-240`; the average-coordinate template fails with `-52.5`.
- The comparison is deliberately limited to this sparse template class; it does not assert global nonexistence of an unrestricted one-node polynomial certificate.

## Structural problem sizes for the platoon graphs

Before Positivstellensatz domain multipliers are expanded, the one-node graph has `2` SOS-1 conditions, `2` SOS-2 conditions, and `1` SOS-3 condition (`5` total). The submitted two-node graph has `4`, `8`, and `8`, respectively (`20` total). A full quadratic template in the four pair variables `(x,y)` has `15` coefficients, so the one-node and two-node certificate families contain `15` and `60` free certificate coefficients before multiplier variables are added.

## Environment limitation

The analytical and Python tests were executed in this audit environment. Julia and MOSEK were not available, so the new TSSOS scripts were reviewed statically but not executed here. They intentionally refuse to export `SLOW_PROGRESS` or `ALMOST_OPTIMAL` results.
