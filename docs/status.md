# Status, review and open decisions

This public draft records the review of 11 December 2026. The targets remain open for discussion.

## Review status

Three levels are used. **Drafted** means written and not checked further. **Self-audited** means checked by the side that drafted it. **Human-reviewed** means read and accepted by a named person.

The Phase 1 and 2 targets and their audit were drafted with AI assistance. The review recorded here is an AI self-audit. The repository records no named human sign-off on these targets or their physics.

| Item | Where | Status |
|---|---|---|
| Lattice regulator and signed Majorana integral | [Lattice.lean](../lean/SuperYM/Lattice.lean) | Self-audited |
| Gluino mass prescription | [Mass.lean](../lean/SuperYM/Mass.lean), [phase 1](phase-1.md) | Self-audited; tree-level check outside Lean |
| Phase 1 target `SuperYM.Phase1` | [Phase1.lean](../lean/SuperYM/Phase1.lean) | Self-audited |
| Wilson-loop coupling and one-loop law | [Coupling.lean](../lean/SuperYM/Coupling.lean), [phase 2](phase-2.md) | Self-audited; tree normalization checked numerically outside Lean |
| Phase 2 target `SuperYM.Phase2` | [Phase2.lean](../lean/SuperYM/Phase2.lean) | Self-audited |
| Control lemmas | [Controls.lean](../lean/SuperYM/Controls.lean) | Proofs checked by Lean; statements self-audited |
| Imported Euclidean and Wightman predicates | pinned QCD archive, see below | Euclidean spin clauses checked against Phase 1. Full physics review open. |
| Phases 3–7 | [later phases](later-phases.md) | Drafted; no Lean |

The [audit](audit-phases-1-2.md) records what the self-audit covered and the decisions it leaves open. The README names two questions for independent physics review: the single-gluino Ward scheme in the interacting theory, and the scope of the generating fields.

## What the targets take on trust

Both targets use definitions from the pinned QCD archive. The Yang–Mills group reports that the archive compiled and passed its supplied Comparator checks. That result concerns the QCD submission. The SYM challenge uses its own regulator and field identifications, whose physical interpretation still needs review. [Pinned archive](https://github.com/yang-mills-group/OpenAI-QCD-20261104/tree/53f81cafe5cb9cd18cd0d5b49b8364cce50a0fe7/proof) · [Group verification summary](https://github.com/yang-mills-group/QCD#results-and-assessments)

| Imported module | What the targets use from it |
|---|---|
| `YM.Wilson.Law` | Link configurations on a periodic lattice, the product Haar measure `Wilson.prior`, and the Wilson factor `Wilson.bare`. The plaquette convention is recorded in the [audit](audit-phases-1-2.md#gauge-coupling). |
| `YM.QCD.Grass.Foundation` | The finite Grassmann algebra `Alg`, its generators `atom`, and the coefficient functional `coef` on the basis of ordered monomials. |
| `YM.Massive.Target.Covers` | Gamma matrices, the charge-conjugation matrix `chargeMatrix`, the Euclidean and Lorentzian spin groups `EuPin` and `RealSpin`, and the convention statement `Geometry`. |
| [`YM.Massive.Target.Euclidean`](https://github.com/yang-mills-group/OpenAI-QCD-20261104/blob/53f81cafe5cb9cd18cd0d5b49b8364cce50a0fe7/proof/YM/Massive/Target/Euclidean.lean) | The field space `Fields` and the predicate `Fields.Euclidean` on separated-point correlations: translation and rotation covariance, reflection conjugation, graded exchange, normalization, smoothness with power bounds near collisions, the derivative rule, reflection positivity in every direction, slab bounds, and a positive reflected two-point function for every nonzero field. |
| [`YM.Massive.Target.Wightman`](https://github.com/yang-mills-group/OpenAI-QCD-20261104/blob/53f81cafe5cb9cd18cd0d5b49b8364cce50a0fe7/proof/YM/Massive/Target/Wightman.lean) | `Reconstruction` and its predicate `Theory`: analytic continuation of the same correlations with tempered boundary values, a Hilbert space with a cyclic unit vacuum, covariant field operators on a dense domain, spectrum in the forward cone, a one-dimensional space of vectors invariant under translations and real-spin transformations together, hermiticity, graded locality, and injectivity of the field map. |

**Euclidean spin clauses.** The QCD predicate `Fields.System` depends on a six-flavor calibration. The SYM predicate `Realizes` now states its model-independent orbit continuity, level preservation and infinitesimal-generator clauses directly. Its sign/parity clause follows from the existing spatial matching and Wightman grading. Phase 2 uses the same `Realizes` through `MassiveContinuumLimit`. [Lean requirements and sign proof](../lean/SuperYM/Phase1.lean) · [Spin audit](audit-phases-1-2.md#euclidean-spin-action)

### Open questions about the imports

- **Unused slots.** `Fields` carries a flavor action, a charge map and regulator quotient maps that belong to six-flavor QCD. `SuperYM.Realizes` places no condition on them. They should be shown to be inert, or the carrier replaced.
- **Upstream open questions.** The group's [QCD assessment](https://github.com/yang-mills-group/QCD/blob/main/docs/assessment-1.pdf) leaves open the current normalization, contact terms and the meaning of the fitted masses. Those concern parts of the archive that the targets here avoid, as the README says, but nobody has checked that the avoidance is complete.

## Licence

No licence has been chosen for this repository.

At revision `53f81ca`, the QCD archive has no top-level licence file. Its notice identifies incorporated Wilson Yang–Mills material and Mathlib adaptations under Apache-2.0. GitHub reports no repository licence for the archive. The separate QCD results repository has an Apache-2.0 licence. We found no archive-wide licence grant for the QCD-specific Lean additions in the pinned materials. Their reuse terms remain open. [Archive tree](https://github.com/yang-mills-group/OpenAI-QCD-20261104/tree/53f81cafe5cb9cd18cd0d5b49b8364cce50a0fe7) · [Pinned notice](https://github.com/yang-mills-group/OpenAI-QCD-20261104/blob/53f81cafe5cb9cd18cd0d5b49b8364cce50a0fe7/NOTICE) · [Results repository licence](https://github.com/yang-mills-group/QCD/blob/main/LICENSE)

## Entering

What is fixed now: an entry is a Lean proof of `SuperYM.Phase1` or `SuperYM.Phase2` against the definitions in `lean/SuperYM`, with no proof holes and no new axioms. A counterexample, or a demonstrated defect in a target, also counts as an outcome. The [README](../README.md#build-and-check-the-draft) gives the build commands.

Not yet decided:

- **Freezing.** The targets are drafts. No revision has been declared frozen, so there is nothing yet to submit against.
- **Submission check.** The proposed check builds the submission, checks the claimed theorem and its dependencies for proof holes and new axioms, and compares the statements against the frozen reference with Comparator. Whether an existing harness can take a dependency this large has not been tested.
- **Rules.** Proposed and not agreed: time-boxed rounds, a cost and methods report with each entry, and a split between public statements and held-back controls.
- **Contact.** No contact or submission address has been named.

## Related work

The [October Yang–Mills assessment](https://github.com/yang-mills-group/YM/blob/main/docs/assessment-1.pdf) and [November follow-up](https://github.com/yang-mills-group/submissions/blob/main/docs/assessments/november-4-assessment.pdf) discuss how to check that a continuum theory comes from the stated lattice model. The [massive QCD assessment](https://github.com/yang-mills-group/QCD/blob/main/docs/assessment-1.pdf) discusses the fermion mass and current normalization questions relevant to phase 1.

[Back to the challenge](../README.md) · [Audit](audit-phases-1-2.md)
