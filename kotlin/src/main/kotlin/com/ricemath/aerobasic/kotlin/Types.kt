// DO NOT EDIT: written by tools/gen_kotlin.py from the Java sources.
package com.ricemath.aerobasic.kotlin

import com.ricemath.aerobasic.AeroBasic
import com.ricemath.aerobasic.AeroBasicException

/** The Java type `Measured`. */
typealias Measured = com.ricemath.aerobasic.Measured

/** The Java type `UncertainResult`. */
typealias UncertainResult = com.ricemath.aerobasic.UncertainResult

/** The Java type `UncertainOutput`. */
typealias UncertainOutput = com.ricemath.aerobasic.UncertainOutput

/** The Java type `Warning`. */
typealias Warning = com.ricemath.aerobasic.Warning

/** The Java type `AeroBasicException`. */
typealias AeroBasicException = com.ricemath.aerobasic.AeroBasicException

/** The kind of an error. */
typealias ErrorKind = AeroBasicException.Kind

/** Result values in the order of the C output. */
typealias Atmosphere = AeroBasic.Atmosphere

/** Result values in the order of the C output. */
typealias AtmosphereF = AeroBasic.AtmosphereF

/** Half thickness and slope of a NACA 6-series section. */
typealias Thickness6 = AeroBasic.Thickness6

/** Single precision half thickness and slope of a NACA 6-series section. */
typealias Thickness6F = AeroBasic.Thickness6F

/** Result values in the order of the C output. */
typealias Camber = AeroBasic.Camber

/** Result values in the order of the C output. */
typealias CamberF = AeroBasic.CamberF

/** Result values in the order of the C output. */
typealias Surface = AeroBasic.Surface

/** Result values in the order of the C output. */
typealias SurfaceF = AeroBasic.SurfaceF

/** Result values in the order of the C output. */
typealias ThicknessMax = AeroBasic.ThicknessMax

/** Result values in the order of the C output. */
typealias ThicknessMaxF = AeroBasic.ThicknessMaxF

/** Result values in the order of the C output. */
typealias Point = AeroBasic.Point

/** Result values in the order of the C output. */
typealias PointF = AeroBasic.PointF

/** Result values in the order of the C output. */
typealias JoukowskiLift = AeroBasic.JoukowskiLift

/** Result values in the order of the C output. */
typealias JoukowskiLiftF = AeroBasic.JoukowskiLiftF

/** Result values in the order of the C output. */
typealias LiftingLine = AeroBasic.LiftingLine

/** Result values in the order of the C output. */
typealias LiftingLineF = AeroBasic.LiftingLineF

/** Result values in the order of the C output. */
typealias WingLift = AeroBasic.WingLift

/** Result values in the order of the C output. */
typealias WingLiftF = AeroBasic.WingLiftF

/** Result values in the order of the C output. */
typealias Naca5ReflexConstants = AeroBasic.Naca5ReflexConstants

/** Result values in the order of the C output. */
typealias Naca5ReflexConstantsF = AeroBasic.Naca5ReflexConstantsF

/** Result values in the order of the C output. */
typealias Naca6GH = AeroBasic.Naca6GH

/** Result values in the order of the C output. */
typealias Naca6GHF = AeroBasic.Naca6GHF

/** Result values in the order of the C output. */
typealias Naca5Constants = AeroBasic.Naca5Constants

/** Result values in the order of the C output. */
typealias Naca5ConstantsF = AeroBasic.Naca5ConstantsF

/** Result values in the order of the C output. */
typealias Panel = AeroBasic.Panel

/** Result values in the order of the C output. */
typealias PanelF = AeroBasic.PanelF

/** Result values in the order of the C output. */
typealias ThinAirfoil = AeroBasic.ThinAirfoil

/** Result values in the order of the C output. */
typealias ThinAirfoilF = AeroBasic.ThinAirfoilF

/** Strip spacing of the general vortex lattice: C code 0 or 1. */
typealias Spacing = AeroBasic.Spacing

/** The Java type Section. */
typealias Section = AeroBasic.Section

/** The Java type SectionF. */
typealias SectionF = AeroBasic.SectionF

/** Lift, induced drag and a moment coefficient. */
typealias WingMoment = AeroBasic.WingMoment

/** Single-precision { */
typealias WingMomentF = AeroBasic.WingMomentF

/**
 * Makes a measured input.
 * @param value the nominal value
 * @param stdDev the standard deviation; the default 0.0 means an exact input
 */
fun measured(value: Double, stdDev: Double = 0.0): Measured = Measured(value, stdDev)
