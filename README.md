# Construct four-dimensional supersymmetric Yang–Mills theory in Lean

The challenge is to start with an SU(2) Wilson gauge field and one adjoint Majorana gluino, take the continuum limit, and recover the predictions of four-dimensional $\mathcal N=1$ supersymmetric Yang–Mills theory. Entrants prove progressively stronger statements about the theory built from those lattice variables. The first two phases concern the **massive, softly broken theory**. Supersymmetry itself becomes a target after the gluino mass is tuned to zero.

**Public draft for review.** The Lean statements for [phase 1](lean/SuperYM/Phase1.lean) and [phase 2](lean/SuperYM/Phase2.lean) are open problems. Phases 3–7 are proposed requirements. An AI self-audit covered the gluino-mass normalization, the independent coupling calculation and the controls for free theories and different matter content. No human review is recorded. [Review status and open decisions](docs/status.md) · [Phase 1–2 audit](docs/audit-phases-1-2.md)

Lengths are measured in units of one fixed reference length. At cutoff index $k$ the lattice spacing is $1/[2(k+1)]$, and at volume index $v$ the box has period $v+4$. The gluino-mass fit uses separations $1$ and $3/2$, with a separate check at $5/4$. The running coupling uses a Creutz ratio of Wilson loops approaching a square of side length $0<r\leq 1$.

| Phase | What a solution establishes | Requirements |
|---|---|---|
| 1. Massive construction | At one positive measured gluino mass, gauge and gluino composite correlations converge and give a positive-metric relativistic theory. | [Regulator, mass and continuum limit](docs/phase-1.md) |
| 2. Ultraviolet running | On the same construction, the coupling measured with square Wilson loops has one-loop coefficient 6. Pure SU(2) gives the separate control value $22/3$. | [Coupling, normalization and UV test](docs/phase-2.md) |
| 3. Massless limit | Tune the measured gluino mass to zero at a fixed physical coupling and construct the limiting theory. | [Critical tuning](docs/later-phases.md#phase-3-massless-limit) |
| 4. Supersymmetry | Establish the supercurrent Ward identity, including contact terms at insertions. | [Supercurrent](docs/later-phases.md#phase-4-supersymmetry-ward-identity) |
| 5. R-symmetry anomaly | Recover the anomaly coefficient and the surviving discrete chiral symmetry, $\mathbb Z_4$ for SU(2). | [Anomaly](docs/later-phases.md#phase-5-r-symmetry-anomaly) |
| 6. Witten index | Compute the graded trace on a spatial three-torus. The SU(2) target is 2. | [Index](docs/later-phases.md#phase-6-witten-index) |
| 7. Condensate and vacua | Construct the infinite-volume vacua distinguished by the phase of the gluino condensate. For SU(2) there should be two. | [Vacuum structure](docs/later-phases.md#phase-7-gluino-condensate-and-vacua) |

## Starting point

The Lean project pins the [November massive-QCD construction](https://github.com/yang-mills-group/OpenAI-QCD-20261104/tree/53f81cafe5cb9cd18cd0d5b49b8364cce50a0fe7/proof). It imports the Wilson lattice, finite Grassmann algebra, gamma matrices, and continuum Euclidean and Wightman predicates. The new code specifies SU(2) adjoint transport, a single Majorana integral and the observables used to identify the theory. QCD's six-flavor mass fit and its assumed-in-the-path UV slope do not enter either target. The [QCD assessment](https://github.com/yang-mills-group/QCD/blob/main/docs/assessment-1.pdf) explains the upstream normalization issues. The status page records which Euclidean spin clauses were checked and which imported definitions still need review. [Trusted base](docs/status.md#what-the-targets-take-on-trust)

## Build and check the draft

With Elan installed, run these commands from the checkout. Lake obtains the pinned QCD and Mathlib dependencies. Building the target library compiles the imported reference modules.

~~~sh
cd lean
lake build
lake env lean Challenge.lean
~~~

The first command inside `lean/` builds the definitions. The second checks the [entrant template](lean/Challenge.lean) and reports two intentional `sorry` warnings. A phase-1 entry supplies a proof of `SuperYM.Phase1`. A phase-2 entry supplies a proof of `SuperYM.Phase2`, which also yields phase 1 by projection. The template is separate from the reference library. For an actual submission the claimed theorem and its dependencies must check without proof holes or new axioms against the frozen definitions. A mathematical counterexample or a defect in a target is also a relevant outcome.

The draft builds on Lean 4.32.0. Before freezing the targets, we welcome independent physics review of the single-gluino Ward scheme in the interacting theory and the scope of the generating fields. The [licence](docs/status.md#licence), [submission check, rules and contact](docs/status.md#entering) remain open.
