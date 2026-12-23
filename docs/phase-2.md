# Phase 2. Measure the one-loop coefficient on the constructed theory

**Draft Lean target.** Prove `SuperYM.Phase2`. A single run must satisfy `MassiveContinuumLimit` and the SU(2) ultraviolet law below. The observable is a Creutz ratio of four rectangular Wilson-loop **expectations**. The observable, tree normalization, order of limits and coefficient are specified by the reference library. [Phase 2 statement](../lean/SuperYM/Phase2.lean) · [Coupling definition](../lean/SuperYM/Coupling.lean)

## The measured coupling

Let $W_{p,q}$ be the normalized expectation of half the fundamental trace of the rectangle with sides $p,q$ links in the first spatial direction and Euclidean time. Take the four means separately in the signed Majorana ensemble of phase 1. For a target square of physical side length $0<r\leq1$ and spacing $a$, set $p=\lfloor r/a\rfloor$. Use the real, positive values of the four means. The target requires those domain conditions eventually in every box, so Lean's totalized logarithm or division at zero cannot produce a passing reading.

$$
g^2_{\square}(v,k;r)=
-\frac{(p+1/2)^2}{K_\square}
\log\frac{W_{p+1,p+1}W_{p,p}}{W_{p+1,p}W_{p,p+1}},
\qquad K_\square=\frac{C_F(\pi+2)}{4\pi^2},\qquad C_F=\frac34.
$$

The four loops cancel perimeter and corner factors common to the mixed difference. The midpoint factor converts the mixed difference to the dimensionless square-loop observable. At fixed $r$, take $k\to\infty$ at **each** period first, then take the phase-1 volume subsequence to infinity. The resulting number is $g_\square^2(r)$. Every side length uses the same bare trajectory and volume subsequence. [Creutz ratio implementation](../lean/SuperYM/Coupling.lean) · [Wilson-loop coupling scheme, Bilgici et al.](https://arxiv.org/abs/0902.3768)

**Tree normalization.** Use $\operatorname{tr}(T_aT_b)=\delta_{ab}/2$ and the Euclidean propagator $\delta_{\mu\nu}/(4\pi^2 x^2)$. For opposite parallel sides of length $T$ separated by $R$, the geometric integral is $I(R,T)=2(T/R)\arctan(T/R)-\log(1+T^2/R^2)$. Both pairs give $C_F[I(R,T)+I(T,R)]/(4\pi^2)$ in the coefficient of $g^2$ in $\log W$. Acting with $-R^2\partial_R\partial_T$ and setting $T=R$ gives $K_\square$. This is the infinite-volume square normalization. Finite boxes provide intermediate limits at fixed physical $r$, with $r/L$ tending to zero afterward.

## The acceptance law

Phase 1 requires a strictly positive reading at square side length 1. Phase 2 requires a positive measured coupling at **every** $0<r\leq1$ and the limit

$$
\lim_{r\downarrow0}\frac{1}{g_\square^2(r)\log(1/r)}
=\frac{6}{8\pi^2}.
$$

The convention is $\mu\,dg/d\mu=-b_0g^3/(16\pi^2)+\cdots$. For SU(2) the gauge contribution is $22/3$ and one adjoint Majorana fermion contributes $-4/3$, giving $b_0=6$. For SU($N$) the corresponding coefficient is $3N$. The acceptance law tests leading logarithmic running. An all-orders perturbative expansion or a differentiable beta function would be a stronger target. [One-loop SYM normalization](https://arxiv.org/pdf/hep-th/0405112) · [Lean law and uniqueness proof](../lean/SuperYM/Coupling.lean)

## Controls and review

- `PureGaugeControl` removes the gluino integral and uses the same rectangle, normalization, order of limits and slope predicate. It allows a separately tuned pure-gauge trajectory. Its target coefficient is $22/3$. This is a separate open control problem.
- `loopLaw_unique` proves that a fixed sequence of loop measurements on one run can satisfy at most one coefficient. Thus the same measurements cannot pass both the SYM and pure-gauge slopes. At each fixed side length, the ordered limit of the coupling is also unique.
- Multiplying every loop by a perimeter factor $\exp[-c(p+q)]$ leaves the finite Creutz ratio invariant. Changing the overall normalization of $g^2$ changes the ultraviolet slope. These checks distinguish harmless lattice factors from an incorrect coupling convention.

The [normalization audit](audit-phases-1-2.md) checks the tree coefficient against the Wilson action, including an independent numerical contour integral. Existence and positivity of the loop readings in the signed ensemble are obligations for the entrant. Two fundamental Dirac flavors share the coefficient 6. The fixed microscopic adjoint Majorana measure and the continuum field requirements give separate matter-content tests. November pure YM provides a precedent for tying the coupling to a measured observable on one hierarchy. Its published measurement uses a different observable. [November pure-YM measurement](https://github.com/yang-mills-group/OpenAI-YM-20261104/blob/c1bb5a5566b2bad9d593980d470439f815895317/lean/YangMills/PerturbativeMatching/Measurement.lean)

[Back to the challenge](../README.md) · [Phase 1](phase-1.md) · [Later phases](later-phases.md)
