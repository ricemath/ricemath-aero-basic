import math
import sys

sys.path.insert(0, "/home/kevin/.cache/skybuild-keeper-runs/run-122822-9a43938c365f4447a07e2023084ca14a/demand-53b65750da554ab8b1d22dea81552f29-20261213-171613/work/python")
import pyrmathaerobasic as aero

T = aero.TrailingEdge
a = math.radians(4)
print(aero.BACKEND)
print(repr(aero.naca4_thickness(0.12, 0.3, T.CLOSED)))
print(aero.naca4_camber(0.02, 0.4, 0.2))
print(aero.naca4_surface(0.02, 0.4, 0.12, 0.5, T.CLOSED))
print(aero.naca4_thickness_max(0.12, T.CLOSED))
print(aero.naca5_constants(0.3, 0.15))
print(aero.naca5_camber(0.3, 0.15, 0.5))
print(aero.naca5_surface(0.3, 0.15, 0.12, 0.5, T.CLOSED))
print(aero.thin_naca4(0.02, 0.4, a))
print(repr(aero.thin_naca4_fourier(0.02, 0.4, 1)))
print(aero.joukowski_point(0.1, 0.05, 1.0))
print(aero.joukowski_lift(0.1, 0.05, a))
print(repr(aero.joukowski_cp(0.1, 0.05, a, 1.0)))
print(aero.naca4_nodes(0.02, 0.4, 0.12, T.CLOSED, 4))
sq = ((1.0, 0.0), (0.0, -0.1), (-1.0, 0.0), (0.0, 0.1), (1.0, 0.0))
nodes = aero.naca4_nodes(0.0, 0.0, 0.12, T.CLOSED, 8)
p = aero.hess_smith(nodes, a)
print(p.cl_circulation, p.cl_pressure, p.cm_origin, len(p.cp))
print(aero.lifting_line(8, 0.5, a, 0.0, 2 * math.pi, 20))
print(aero.elliptic_wing(8, 2 * math.pi, a))
print(aero.vlm(8, 0.5, 0.2, a, 40))
print(aero.solve_dense([[2, 1, 5], [1, 3, 10]], 2))
print(aero.solve_dense([[1, 2, 3], [2, 4, 6]], 2) if False else "")
for call in (
    lambda: aero.naca4_thickness(0.12, 1.5, T.CLOSED),
    lambda: aero.naca4_thickness(float("nan"), 0.3, T.CLOSED),
    lambda: aero.solve_dense([[1, 2, 3], [2, 4, 6]], 2),
    lambda: aero.joukowski_cp(0.1, 0.05, a, 0.0),
    lambda: aero.vlm(8, 0.5, 0.2, a, 3),
    lambda: aero.joukowski_lift(0.0, 0.0, a),
):
    try:
        print(call())
    except aero.AeroBasicError as e:
        print(type(e).__name__, e.kind.name, repr(e.name), repr(e.reason), e.position, e.steps, e)
print(aero.vlm_f32(8, 0.5, 0.2, a, 40))
print(aero.__version__)
