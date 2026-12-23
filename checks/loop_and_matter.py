"""Independent weak-coupling and finite Wilson-stencil controls (NumPy/SciPy)."""
from fractions import Fraction
from math import exp, log, pi

import numpy as np
from scipy.integrate import quad


def opposite_sides(distance, length):
    # ∫ds dt / (distance² + (s-t)²) for two parallel finite segments.
    return quad(lambda u: 2*(length-u)/(distance**2 + u**2), 0, length)[0]


def check_square():
    casimir = 3 / 4
    tree = casimir * (pi + 2) / (4*pi**2)
    previous_error = 1
    for p in (8, 16, 32, 64):
        def loop(i, j, perimeter=0, corner=0):
            coefficient = casimir*(opposite_sides(i, j) + opposite_sides(j, i))/(4*pi**2)
            # Exponentiation is a convenient model with this exact tree log.
            return exp(coefficient - perimeter*(i+j) + corner)

        def read(perimeter, corner):
            ratio = (loop(p+1, p+1, perimeter, corner)*loop(p, p, perimeter, corner) /
                     (loop(p+1, p, perimeter, corner)*loop(p, p+1, perimeter, corner)))
            return -(p+0.5)**2 * log(ratio)

        value = read(0, 0)
        assert abs(value - read(0.04, 0.3)) < 5e-11
        error = abs(value/tree - 1)
        assert error < previous_error
        previous_error = error
        print(f"p={p:2}  measured/tree={value/tree:.9f}")
    assert previous_error < 2e-4


def log_fermion_weight(angle, charges, multiplicity, majorana, side=8, mass=0.3):
    """Flat spatial holonomy, antiperiodic time, Wilson r=1. Compute log |weight|.
    A positive bare mass keeps the free Dirac blocks nonsingular on this path.
    """
    grid = np.indices((side,)*4).astype(float)
    grid[3] += 0.5
    log_det = 0
    for charge in charges:
        momenta = (2*pi/side)*grid
        momenta[0] += charge*angle/side
        wilson_mass = mass + np.sum(1-np.cos(momenta), axis=0)
        norm_squared = wilson_mass**2 + np.sum(np.sin(momenta)**2, axis=0)
        log_det += 2*np.log(norm_squared).sum()
    return log_det * multiplicity * (0.5 if majorana else 1)


def check_matter():
    # Matter index alone cannot distinguish these two SU(2) theories.
    def beta0(weyl_index):
        return Fraction(22, 3) - Fraction(2, 3)*weyl_index
    assert beta0(2) == beta0(4*Fraction(1, 2)) == 6
    assert beta0(4) == Fraction(14, 3)
    assert beta0(0) == Fraction(22, 3)
    adjoint = [-1, 0, 1]
    fundamental = [-0.5, 0.5]

    def response(angle, charges, multiplicity, majorana):
        return (log_fermion_weight(angle, charges, multiplicity, majorana)
                - log_fermion_weight(0, charges, multiplicity, majorana))

    adj_center = response(2*pi, adjoint, 1, True)
    fund_center = response(2*pi, fundamental, 2, False)
    adj_half_turn = response(pi, adjoint, 1, True)
    assert abs(adj_center) < 1e-8 and abs(fund_center) > 1e-3
    assert abs(adj_half_turn) > 1e-3  # quenching would give zero
    assert abs(response(pi, adjoint, 1, False) - 2*adj_half_turn) < 1e-8
    print(f"central holonomy Δlog|weight|: adjoint Majorana {adj_center:.8g}, "
          f"two fundamental Dirac {fund_center:.8g}")
    print(f"noncentral holonomy Δlog|weight|: adjoint Majorana {adj_half_turn:.8g}")


if __name__ == "__main__":
    check_square()
    check_matter()
