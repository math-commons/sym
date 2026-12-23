"""Free-continuum diagnostic for the Ward mass (requires NumPy and SciPy)."""
from itertools import combinations
from math import pi

import numpy as np
from scipy.special import kv


# The gamma matrices and charge matrix used by the pinned QCD package.
sx = np.array([[0, 1], [1, 0]])
sy = np.array([[0, -1j], [1j, 0]])
sz = np.diag([1, -1])
gamma = np.array([np.kron(sx, np.eye(2)), *(np.kron(sy, p) for p in (sx, sy, sz))])
charge = gamma[0] @ gamma[2]
planes = list(combinations(range(4), 2))
chi = np.array([gamma[i] @ gamma[j] for i, j in planes])
magnetic = np.array([s if j < 3 else 0*s for s, (i, j) in zip(chi, planes)])
supercurrent = [-chi @ gamma[a] for a in range(4)]
mixing = [
    np.array([gamma[j] if i == a else -gamma[i] if j == a else 0*gamma[a]
              for i, j in planes])
    for a in range(4)
]


def correlation(point, mass, sink, source):
    """Contract free field strengths and one Majorana propagator. Color is common."""
    radius = np.linalg.norm(point)
    # Minus the Hessian of the massless scalar propagator.
    hessian = (2*np.eye(4)/radius**4 - 8*np.outer(point, point)/radius**6) / (4*pi**2)
    strengths = np.array([
        [(j == l)*hessian[i, k] - (j == k)*hessian[i, l]
         - (i == l)*hessian[j, k] + (i == k)*hessian[j, l] for k, l in planes]
        for i, j in planes
    ])
    radial_gamma = sum(point[a] * gamma[a] for a in range(4)) / radius
    dirac = mass**2 / (4*pi**2*radius) * (
        kv(1, mass*radius)*np.eye(4) + kv(2, mass*radius)*radial_gamma
    )
    return np.einsum("pq,pab,bc,qdc->ad", strengths, sink, dirac @ (-charge), source)


def readings(mass, time, source):
    point = np.array([0, 0, 0, time])
    step = 1e-4

    def divergence(current):
        total = np.zeros((4, 4), dtype=complex)
        for axis, direction in enumerate(np.eye(4)):
            for offset, weight in [(-2, 1), (-1, -8), (1, 8), (2, -1)]:
                total += weight * correlation(
                    point + step*offset*direction, mass, current[axis], source
                ) / (12*step)
        return total

    return divergence(supercurrent), divergence(mixing), correlation(point, mass, chi, source)


def free_scale_ratio():
    """At unit time, magnetic and electric plane covariances have opposite signs.
    Only small Gaussian integers occur in these Clifford contractions.
    """
    def contractions(ops, dirac):
        return np.array([
            sum((-1 if j == 3 else 1) * left[k] @ dirac @ (-charge) @ right[k].T
                for k, (_, j) in enumerate(planes))
            for left in ops for right in ops
        ])

    norms = []
    for ops in ([chi], supercurrent):
        assert not np.any(contractions(ops, np.eye(4)))
        coefficient = contractions(ops, gamma[3])
        norms.append(np.vdot(coefficient, coefficient).real)
    assert norms == [144, 768]
    return (norms[0] / norms[1])**0.25


def check(mass):
    s, t, x = np.stack([readings(mass, time, magnetic) for time in (1, 1.5)], axis=1)
    # Solve the real least-squares system independently of Lean's closed formula.
    design = np.column_stack((t.ravel(), -x.ravel()))
    design = np.vstack((design.real, design.imag))
    target = -np.concatenate((s.real.ravel(), s.imag.ravel()))
    (z, b), _, rank, _ = np.linalg.lstsq(design, target, rcond=None)
    s, t, x = readings(mass, 1.25, chi)
    error = np.linalg.norm(s + z*t - b*x) / np.linalg.norm(mass*x)
    assert rank == 2 and abs(z) < 1e-8 and abs(b - mass) < 1e-8 and error < 1e-8
    point = np.eye(4)[3]
    chi_scale = np.linalg.norm(correlation(point, mass, chi, chi))**0.5
    current = [s_op + z*t_op for s_op, t_op in zip(supercurrent, mixing)]
    current_scale = np.linalg.norm([correlation(point, mass, left, right)
                                    for left in current for right in current])**0.5
    raw_mass = b * chi_scale / current_scale
    assert abs(chi_scale / current_scale - free_scale_ratio()) < 1e-8
    measured_mass = (16/3)**0.25 * raw_mass
    assert abs(measured_mass - mass) < 1e-8
    assert abs(raw_mass / mass - 1) > 0.3
    for axis in range(4):
        pair = correlation(-np.eye(4)[axis], mass, chi, chi)
        gram = -charge @ gamma[axis] @ pair
        assert np.allclose(gram, gram.conj().T) and min(np.linalg.eigvalsh(gram)) > 0
    print(f"input={mass:g}  fitted={b:.12g}  old={raw_mass:.9g}  "
          f"calibrated={measured_mass:.12g}  validation residual={error:.2e}")


if __name__ == "__main__":
    for input_mass in (0.2, 0.5, 1, 2):
        check(input_mass)
