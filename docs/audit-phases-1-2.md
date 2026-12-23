# Pre-freeze audit of the phase 1 and 2 targets

**Disposition.** The Creutz coupling has the intended SU(2) tree normalization. The first draft's final mass reading at tree level was $0.6580370065\,m$. This revision gives $m$ and strengthens the Ward and interaction tests. The local reference library builds and its negative controls are kernel-checked. These targets remain drafts pending independent review of the interacting mass prescription and the observable sector. No existence result for either phase is claimed.

## Gluino mass

The two fit columns contain the complex spin components of the correlations of $\nabla\cdot T$ and $\chi$ with the magnetic probe. Solving $\mathbf s+z\,\mathbf t=b\,\mathbf x$ by real least squares, in the notation of [phase 1](phase-1.md#the-gluino-mass-at-reference-length-1), gives the signs in `WardFit.mix` and `WardFit.coefficient`. The clover contraction runs over $\mu<\nu$, the symmetric derivative divides by $2a$, and the Wilson action has one Majorana factor $1/2$. A free Maxwell and massive-gluino Wick calculation on separated probes yields $z=0$ and $b=m$. That was the endpoint of the original numerical test. [Lean mass definition](../lean/SuperYM/Mass.lean) · [Ward-identity conventions, equations 3–16](https://arxiv.org/pdf/1802.07067)

The final estimator additionally multiplies by $N_\chi/N_J$. To evaluate that ratio, put the separation on the time axis. The free field-strength covariance is diagonal on the six antisymmetric planes, with opposite signs on electric and magnetic planes. Up to common color and radial factors, the Majorana propagator has the form $(A\,1+B\,\gamma_4)C^{-1}$. The identity part cancels in both contractions. In the pinned Clifford convention the spin sum of squared norms for $\chi\chi$ is $144|B|^2$. For the sixteen $S_\mu S_\nu$ blocks together it is $768|B|^2$. The fourth root gives $N_\chi/N_J=(3/16)^{1/4}$ for every positive tree mass. The revised current is $\kappa J/N_J$, with $\kappa=(16/3)^{1/4}$. Consequently $m_X=\kappa b N_\chi/N_J$ agrees with the input mass at tree level. The diagnostic checks the two spin sums separately, solves the fit independently, and checks the final mass at inputs 0.2, 0.5, 1 and 2. Lean checks the solution of the two nondegenerate normal equations and transfers the tree scale ratio to the actual mass estimator. [Free Ward calculation](../checks/free_ward.py) · [Lean controls](../lean/SuperYM/Controls.lean)

Two weaknesses affected how the earlier fit could be interpreted. Finite-cutoff rank could disappear in the limit, and a least-squares solution exists even for inconsistent data. The revision requires a lower bound on the normalized Gram determinant along the selected limits and vanishing relative residuals for both the calibration data and a third, independent probe. The latter uses a nonzero response as its denominator. These are substantive new obligations. The nonperturbative mass is still defined in this position-space scheme. Converting it to a conventional running mass, or identifying its zero with restoration of supersymmetry, requires further work. [Phase 1 requirements](phase-1.md)

## Gauge coupling

The upstream plaquette cost is $1-\operatorname{Re}\operatorname{tr}U_p/2$, one term per unoriented coordinate plane, so $\beta=4/g_0^2$ in the usual SU(2) action convention. The test loop is half the trace in the fundamental representation. With $T_a=\sigma_a/2$, $C_F=3/4$. Integrating the free propagator over the two opposite pairs of sides and taking $-R^2\partial_R\partial_T$ at $T=R$ gives
$$
K_\square=\frac{3(\pi+2)}{16\pi^2}=0.0976785475253\ldots .
$$
As an independent check, numerical quadrature of the opposite-side integrals followed by the **finite** mixed difference gives measured/tree ratios 1.003923, 1.001038, 1.000267 and 1.000068 at side lengths 8, 16, 32 and 64. Perimeter and corner factors cancel. A separate exact Lean example evaluates the implemented finite ratio on an area-law loop table, testing its sign and midpoint factor. This is a continuum tree calculation sampled at four rectangle sizes; the interacting lattice-to-continuum matching is the entrant's problem. [Wilson-loop definition and derivation](phase-2.md) · [Numerical quadrature](../checks/loop_and_matter.py) · [Wilson-loop scheme](https://arxiv.org/abs/0902.3768)

Writing $\mu\,dg/d\mu=-b_0g^3/(16\pi^2)$ gives $d(g^{-2})/d\log\mu=b_0/(8\pi^2)$ to leading order. With $\mu=1/r$ this fixes both the sign and the factor of two in Lean. The measured quantity is $g^2$, so alternative coupling functions cannot be supplied by an entrant. In particular, rescaling a pure-gauge $g^2$ by $11/9$ would fake slope 6 but would fail the prescribed tree normalization. [Lean measurement](../lean/SuperYM/Coupling.lean)

## Can the wrong theory pass?

| Candidate | Check and scope |
|---|---|
| Trivial links or identically unit loop readings | The finite Creutz ratio is 1, so its log and the measured coupling vanish. This fails phase 1 at square side length 1. `unitLoops_zero` proves the result for this loop table. |
| Independent free gauge field and massive free gluino | The mass check alone passes, as it should. After centering, the glue and gluino-bilinear sectors factorize, and their cross-subtraction at distance 1 is zero. Phase 1 now requires a separated product in these sectors that fails to factorize on the reconstructed hierarchy. `factorizedScalars_excluded` excludes this free benchmark even if composite gluino–glue correlations are nonzero. A constant positive continuum loop coupling also has slope zero and fails phase 2. |
| Quenched gluino, pure YM, or a second adjoint Majorana | The signed sea integral is explicit. Replacing it by 1, its absolute value, or an adjoint Dirac determinant changes that definition. For one adjoint Dirac the expected $b_0$ is $14/3$, and for pure gauge it is $22/3$. A run satisfying either measured slope fails slope 6 by Lean uniqueness. Establishing the separate pure-gauge control in this scheme remains open. |
| Two fundamental Dirac fermions | **The slope test alone passes at one loop.** Four fundamental Weyl indices sum to $4(1/2)=2$, the index of one adjoint Weyl fermion. Both give $b_0=6$. In the actual target, the gluino transporter is invariant under $U\mapsto -U$, the algebra has exactly $12n^4$ Grassmann generators on a side-$n$ lattice, and the signed weight is the specific single-Majorana top coefficient. The fundamental transporter changes sign. Moreover, a color singlet built solely from SU(2) fundamental fermions and gauge links must contain an even number of fundamental fermions by the central gauge transformation. Such polynomials cannot supply the required nonzero odd local spinor. |
| Additional invisible fields or a different realization of the same measurements | The target fixes the lattice field content. The continuum statement reconstructs the sector generated by its named observables and requires a cyclic vacuum. A decoupled spectator cannot simply enlarge that cyclic Hilbert space. Correlators restricted to that sector cannot distinguish a larger ambient theory that one never observes. Equivalence or uniqueness of the full continuum theory is outside these targets. |

The finite-matter diagnostic compares flat spatial holonomies on an $8^4$ Wilson lattice at dimensionless mass 0.3. Twisting the fundamental holonomy from $+I$ to $-I$ changes $\log|\text{weight}|$ by zero to rounding for one adjoint Majorana and by 2.581309 for two fundamental Dirac fermions. A noncentral twist changes the adjoint Majorana result by 0.645327. Quenching gives zero, and an adjoint Dirac doubles the change. These winding-mode controls use nonsingular free Wilson blocks in a background link field. The signed Grassmann definition is what fixes the Pfaffian sign on general configurations. [Matter diagnostic](../checks/loop_and_matter.py) · [Central-link and generator-count lemmas](../lean/SuperYM/Controls.lean) · [One-loop representation factors](https://web2.ph.utexas.edu/~vadim/Classes/2022f/qcd-beta.pdf)

## Euclidean spin action

The previous target used the Wightman boost condition to constrain `lie` on the three time–space generators. It left the value at the zero generator unspecified. Phase 1 now requires the derivative of the Euclidean field action along every lifted one-parameter rotation to agree with `lie`. Evaluating this condition on the constant identity path proves `Realizes.lie_zero`. Orbit continuity and preservation of each field level are also explicit requirements. Phase 2 inherits them for the same continuum limit. [Phase 1](../lean/SuperYM/Phase1.lean) · [Control lemma](../lean/SuperYM/Controls.lean)

The original geometry and reconstruction clauses already imply that the Euclidean lift of the identity with matrix $-I$ acts by parity. The identity is a spatial rotation. The geometry supplies a real-spin lift with the same matrix, spatial matching identifies the two field actions, and Wightman grading identifies the real-spin action with parity. Lean checks this deduction in `Realizes.sign`. [Proof](../lean/SuperYM/Phase1.lean)

## Reproduction and remaining decisions

From the repository root, use Python with NumPy and SciPy for the numerical checks.

~~~sh
python3 checks/free_ward.py
python3 checks/loop_and_matter.py
cd lean
lake build
lake env lean Audit.lean
lake env lean Challenge.lean
~~~

The entrant template deliberately warns about its two open proofs. The reference propositions and the control lemmas can be audited using `#print axioms`. Lean checks their definitions and deductions. The continuum Wick and tree-normalization calculations were checked algebraically and numerically outside the kernel.

Before freezing, decide whether this positive-mass position-space scheme, including its conditioning requirement, is the intended benchmark. Review the scalar mixing prescription, the feasibility of a nonfactorizing signal for the named operators, and whether this generated continuum sector suffices. If the desired claim is uniqueness among all possible continuum field contents, it needs additional identification theorems. The signed-measure construction, continuum limits and their physical properties remain proof obligations for entrants.
