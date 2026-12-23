# Proposed requirements for phases 3–7

These sketches describe what a proof would have to identify on the theory constructed in phases 1–2. The massless family, renormalized insertions, contact terms and vacuum-sector definitions require further work before freezing Lean statements. The first release uses SU(2). The SU($N$) predictions indicate the intended generalization.

## Phase 3. Massless limit

Construct a family of phase-2 theories with positive measured gluino mass tending to zero at a **common nonzero reference coupling**. Fix the operator normalization along the family, specify the order of cutoff, volume and mass limits, and prove convergence of the gauge and fermionic observables. Show that a renormalized Ward mass vanishes and that an independent probe detects the same critical tuning. The target should say which bounds remain uniform and allow the selection of a limiting state if the massless theory has several vacua. Wilson fermions allow an additive mass shift, so the critical bare mass must be determined from the measurements. [Lattice Ward-identity analysis](https://arxiv.org/abs/1802.07067)

## Phase 4. Supersymmetry Ward identity

Identify the renormalized supercurrent, its mixing with the second dimension-$7/2$ current, and the supersymmetry variations of a specified collection of gauge-invariant fields. Test the divergence as a distribution in correlations with arbitrary admissible insertions. At zero mass it must vanish away from collisions and produce the required contact terms at collisions. At nonzero measured mass the same conventions must recover the explicit mass-breaking insertion. A calibration at a few fixed separations supplies neither contact terms nor a conserved charge. Fixing the normalization of the charge action is part of writing this target. [Supercurrent and contact terms](https://arxiv.org/pdf/1802.07067)

## Phase 5. R-symmetry anomaly

At zero mass, normalize the topological charge $Q$ to be integral on smooth finite-action backgrounds and give the gluino unit chiral charge. A chiral rotation by angle $\alpha$ must produce anomaly phase $\exp(2iN\alpha Q)$ in a fixed orientation convention. Identify a continuum anomalous Ward identity or equivalent response of the constructed theory and recover the unbroken subgroup of the **classical transformation law**, $\mathbb Z_{2N}$, hence $\mathbb Z_4$ for SU(2). Phase 7 will test how the vacua transform under this discrete symmetry. A formal index coefficient alone leaves the link to the constructed measure to be proved. [Symmetry and index](https://arxiv.org/abs/hep-th/0006010)

## Phase 6. Witten index

Use the massless Hamiltonian on a spatial three-torus, with periodic spatial spin structure, and construct the grading $(-1)^F$. Define the graded trace $\operatorname{Tr}((-1)^F e^{-tH})$ for $t>0$, prove its independence of $t$, and compute 2 for SU(2), or $N$ for SU($N$). The Euclidean version needs **periodic time** for the gluino. Phases 1–2 use antiperiodic time for the ordinary correlation functions. A Lean target must supply the finite-volume Hamiltonian or a justified bridge to the periodic-time functional, with its trace normalization. [Witten on the supersymmetric index](https://arxiv.org/abs/hep-th/0006010) · [Periodic versus thermal boundary conditions](https://arxiv.org/abs/1510.05926)

## Phase 7. Gluino condensate and vacua

In infinite volume construct the extremal supersymmetric vacuum states and a normalized **chiral** gluino bilinear. Prove that its expectation is nonzero and that the $\mathbb Z_{2N}$ generator permutes its phases by $2\pi/N$, leaving $\mathbb Z_2$ in each vacuum. For SU(2), exhibit two distinct vacua with opposite condensates and establish exhaustiveness in the specified class. The centered scalar bilinear of phase 1 has had its one-point function removed. This phase needs its own chiral operator normalization and subtraction prescription. Specify vacuum selection, for example by removing a small symmetry-breaking source after the thermodynamic limit. Counting the signed index on the torus does not alone establish this infinite-volume statement. [Condensate and vacuum structure](https://arxiv.org/abs/2408.16058) · [Index and discrete symmetry](https://arxiv.org/abs/hep-th/0006010)

[Back to the challenge](../README.md) · [Phase 1 requirements](phase-1.md) · [Phase 2 requirements](phase-2.md)
