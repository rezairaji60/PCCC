# Simple case study: single-visit persistence in a nonlinear platoon

**Lead author and repository maintainer:** Reza Iraji  
**Paper coauthors:** Felipe Galarza-Jimenez and Majid Zamani

This is the compact tutorial example from the submitted manuscript. It is retained to illustrate the mechanics of one-node and two-node SOS templates, not as evidence for repeated-visit reasoning.

## Dynamics and state domain

The state `x=(x1,x2)` contains follower and leader velocities. The two polynomial modes are

```math
f_1(x)=\begin{bmatrix}0.01x_2+0.9x_1-0.02x_1^2\\2+0.8x_2-0.04x_2^2\end{bmatrix},\qquad
f_2(x)=\begin{bmatrix}0.9x_1-0.02x_1^2\\2+0.8x_2-0.04x_2^2\end{bmatrix}.
```

The compact domain is

```math
\mathcal X=\{x:0\le x_1\le6,\ 0\le x_2\le6,\ x_2\ge x_1\}.
```

Because both state components are velocities, `x2-x1` is a **leader–follower velocity difference**, not a physical inter-vehicle spacing.

Use

```math
\mathcal X_0=\{x\in\mathcal X:x_2-x_1\le0.3\},\qquad
\mathcal X_{\mathrm{vf}}=\{x\in\mathcal X:x_2-x_1\le0.2\}.
```

Trajectories leave the finite-visit region after one transition and do not return. Consequently, PC-CC3 is satisfied vacuously in this tutorial.

## Reported certificate

The one-node result file records

```math
C_{1,1}(x,y)=-17.8148+35.8671y_2-35.5046y_1.
```

This polynomial is **affine**. It was obtained from a degree-at-most-two template, so the search-template degree and realized polynomial degree must be reported separately.

The two-node submitted functions similarly collapse to destination-indexed functions and are not used to claim a graph advantage. The exact graph-indexed benchmark in `GraphIndexedExample/` supplies the reviewer-facing evidence for distinct relational functions and non-vacuous PC-CC3.
