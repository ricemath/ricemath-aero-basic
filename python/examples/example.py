#!/usr/bin/env python3
# Copyright (c) 2026 Kevin J. Rice
"""The calls of capi/examples/example.c through the Python package: the same output."""

import math

import pyrmathaerobasic as aero

OPEN = aero.TrailingEdge.OPEN

print(f"version {aero.__version__}")
print(f"naca4_thickness t=0.12 x=0.3: {aero.naca4_thickness(0.12, 0.3, OPEN):.15g}")
camber = aero.naca5_camber(0.3, 0.15, 0.25)
print(f"naca5_camber cl=0.3 p=0.15 x=0.25: {camber.yc:.15g} {camber.slope:.15g}")
lift = aero.joukowski_lift(0.1, 0.1, 0.05)
print(
    f"joukowski_lift mu=(0.1,0.1) alpha=0.05: {lift.cl:.15g} {lift.chord:.15g} {lift.gamma:.15g}"
)
wing = aero.lifting_line(8, 0.5, 0.05, 0, 2 * math.pi, 4)
print(f"lifting_line AR=8 taper=0.5 n=4: {wing.cl:.15g} {wing.cdi:.15g} {wing.e:.15g}")
thin = aero.thin_naca4_f32(0.02, 0.4, 0.05)
print("thin_naca4_f32 m=0.02 p=0.4 alpha=0.05:", *(f"{v:.6g}" for v in thin))
try:
    aero.naca4_thickness(0.0, 0.3, OPEN)
except aero.AeroBasicError as error:
    kind = f"{error.kind.value} {error.kind.name.lower()}"
    print(f"failed call naca4_thickness t=0: code {error.status} kind {kind}", end=" ")
    print(f"position {error.position}")
    print(f'detail field "{error.name}" reason "{error.reason}"')
