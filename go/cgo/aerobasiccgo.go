//go:build cgo && ricemath_capi

package aerobasiccgo

/*
#cgo CFLAGS: -I${SRCDIR}/../../capi/include
#cgo LDFLAGS: ${SRCDIR}/../../target/release/libricemath_aero_basic_capi.a -ldl -lpthread -lm
#include "ricemath_aerobasic.h"
*/
import "C"

import (
	"fmt"

	aerobasic "ricemath.com/aero-basic"
)

type (
	// D is a C double pointer.
	D = *C.double
	// F is a C float pointer.
	F = *C.float
	// E is a C error record pointer.
	E = *detail
	// I is a C status code.
	I = C.int32_t

	dbl     = C.double
	flt     = C.float
	detail  = C.RmAerobasicErrorDetail
	edge    = aerobasic.TrailingEdge
	realNum interface{ ~float32 | ~float64 }
)

// bufC allocates a C buffer with the same length as s; nil stays nil.
func bufC[CVal, T realNum](s []T) []CVal {
	if s == nil {
		return nil
	}
	return make([]CVal, len(s))
}

// copyToC copies s into a new C slice; nil stays nil.
func copyToC[CVal, T realNum](s []T) []CVal {
	dst := bufC[CVal](s)
	for i, v := range s {
		dst[i] = CVal(v)
	}
	return dst
}

// copyPairsToC flattens pairs into a new C slice; nil stays nil.
func copyPairsToC[CVal, T realNum](s [][2]T) []CVal {
	if s == nil {
		return nil
	}
	dst := make([]CVal, 2*len(s))
	for i, p := range s {
		dst[2*i] = CVal(p[0])
		dst[2*i+1] = CVal(p[1])
	}
	return dst
}

// slicePtr gives a C pointer for s: nil for nil, a non-nil pointer for non-nil empty slices.
func slicePtr[CVal realNum](s []CVal) *CVal {
	if s == nil {
		return nil
	}
	if len(s) == 0 {
		return new(CVal)
	}
	return &s[0]
}

// out1 calls f with the C pointer of a new scalar result.
func out1[T, CVal realNum](f func(*CVal, *detail) I) (T, error) {
	var o CVal
	var d detail
	err := status(f(&o, &d), &d)
	return T(o), err
}

// out2 calls f with the C pointer of a new 2-value result.
func out2[T, CVal realNum](f func(*CVal, *detail) I) ([2]T, error) {
	var o [2]CVal
	var d detail
	err := status(f(&o[0], &d), &d)
	return [2]T{T(o[0]), T(o[1])}, err
}

// out3 calls f with the C pointer of a new 3-value result.
func out3[T, CVal realNum](f func(*CVal, *detail) I) ([3]T, error) {
	var o [3]CVal
	var d detail
	err := status(f(&o[0], &d), &d)
	return [3]T{T(o[0]), T(o[1]), T(o[2])}, err
}

// out4 calls f with the C pointer of a new 4-value result.
func out4[T, CVal realNum](f func(*CVal, *detail) I) ([4]T, error) {
	var o [4]CVal
	var d detail
	err := status(f(&o[0], &d), &d)
	return [4]T{T(o[0]), T(o[1]), T(o[2]), T(o[3])}, err
}

// status maps a code and its error record to the errors of package aerobasic.
func status(code C.int32_t, d *detail) error {
	if code == C.RM_AEROBASIC_OK {
		return nil
	}
	field, reason := C.GoString(&d.field[0]), C.GoString(&d.reason[0])
	switch C.rm_aerobasic_error_kind(code) {
	case C.RM_AEROBASIC_INVALID_INPUT:
		return &aerobasic.InvalidInputError{Name: field, Reason: reason}
	case C.RM_AEROBASIC_NOT_FINITE:
		return &aerobasic.NotFiniteError{}
	case C.RM_AEROBASIC_NOT_CONVERGED:
		return &aerobasic.NotConvergedError{Steps: uint32(d.index)}
	case C.RM_AEROBASIC_SINGULAR:
		return &aerobasic.SingularError{}
	}
	return fmt.Errorf("aerobasiccgo: status %s (code %d): %s", C.GoString(C.rm_aerobasic_error_kind_name(code)), int32(code), reason)
}

// Naca4Thickness and Naca4ThicknessF32 give the half thickness of a NACA 4-digit section at x.
func Naca4Thickness(t, x float64, te edge) (float64, error) {
	return out1[float64](func(q D, d E) I { return C.rm_aerobasic_naca4_thickness(dbl(t), dbl(x), C.int32_t(te), q, d) })
}

// Naca4ThicknessF32 is the float32 form of Naca4Thickness.
func Naca4ThicknessF32(t, x float32, te edge) (float32, error) {
	return out1[float32](func(q F, d E) I { return C.rm_aerobasic_naca4_thickness_f32(flt(t), flt(x), C.int32_t(te), q, d) })
}

// Naca4Camber and Naca4CamberF32 give the camber and the slope at x.
func Naca4Camber(m, p, x float64) ([2]float64, error) {
	return out2[float64](func(q D, d E) I { return C.rm_aerobasic_naca4_camber(dbl(m), dbl(p), dbl(x), q, d) })
}

// Naca4CamberF32 is the float32 form of Naca4Camber.
func Naca4CamberF32(m, p, x float32) ([2]float32, error) {
	return out2[float32](func(q F, d E) I { return C.rm_aerobasic_naca4_camber_f32(flt(m), flt(p), flt(x), q, d) })
}

// Naca4Surface and Naca4SurfaceF32 give xu, yu, xl and yl at x.
func Naca4Surface(m, p, t, x float64, te edge) ([4]float64, error) {
	return out4[float64](func(q D, d E) I {
		return C.rm_aerobasic_naca4_surface(dbl(m), dbl(p), dbl(t), dbl(x), C.int32_t(te), q, d)
	})
}

// Naca4SurfaceF32 is the float32 form of Naca4Surface.
func Naca4SurfaceF32(m, p, t, x float32, te edge) ([4]float32, error) {
	return out4[float32](func(q F, d E) I {
		return C.rm_aerobasic_naca4_surface_f32(flt(m), flt(p), flt(t), flt(x), C.int32_t(te), q, d)
	})
}

// Naca4ThicknessMax and Naca4ThicknessMaxF32 give the x and the value of the maximum thickness.
func Naca4ThicknessMax(t float64, te edge) ([2]float64, error) {
	return out2[float64](func(q D, d E) I { return C.rm_aerobasic_naca4_thickness_max(dbl(t), C.int32_t(te), q, d) })
}

// Naca4ThicknessMaxF32 is the float32 form of Naca4ThicknessMax.
func Naca4ThicknessMaxF32(t float32, te edge) ([2]float32, error) {
	return out2[float32](func(q F, d E) I { return C.rm_aerobasic_naca4_thickness_max_f32(flt(t), C.int32_t(te), q, d) })
}

// JoukowskiPoint and JoukowskiPointF32 give the x and y of the mapped point.
func JoukowskiPoint(mux, muy, theta float64) ([2]float64, error) {
	return out2[float64](func(q D, d E) I { return C.rm_aerobasic_joukowski_point(dbl(mux), dbl(muy), dbl(theta), q, d) })
}

// JoukowskiPointF32 is the float32 form of JoukowskiPoint.
func JoukowskiPointF32(mux, muy, theta float32) ([2]float32, error) {
	return out2[float32](func(q F, d E) I { return C.rm_aerobasic_joukowski_point_f32(flt(mux), flt(muy), flt(theta), q, d) })
}

// JoukowskiLift and JoukowskiLiftF32 give the three lift values.
func JoukowskiLift(mux, muy, alpha float64) ([3]float64, error) {
	return out3[float64](func(q D, d E) I { return C.rm_aerobasic_joukowski_lift(dbl(mux), dbl(muy), dbl(alpha), q, d) })
}

// JoukowskiLiftF32 is the float32 form of JoukowskiLift.
func JoukowskiLiftF32(mux, muy, alpha float32) ([3]float32, error) {
	return out3[float32](func(q F, d E) I { return C.rm_aerobasic_joukowski_lift_f32(flt(mux), flt(muy), flt(alpha), q, d) })
}

// JoukowskiCp and JoukowskiCpF32 give the pressure coefficient at theta.
func JoukowskiCp(mux, muy, alpha, theta float64) (float64, error) {
	return out1[float64](func(q D, d E) I { return C.rm_aerobasic_joukowski_cp(dbl(mux), dbl(muy), dbl(alpha), dbl(theta), q, d) })
}

// JoukowskiCpF32 is the float32 form of JoukowskiCp.
func JoukowskiCpF32(mux, muy, alpha, theta float32) (float32, error) {
	return out1[float32](func(q F, d E) I {
		return C.rm_aerobasic_joukowski_cp_f32(flt(mux), flt(muy), flt(alpha), flt(theta), q, d)
	})
}

// LiftingLine and LiftingLineF32 give the three lifting-line results; work needs n*(n+1) values.
func LiftingLine(aspectRatio, taper, alphaRoot, washout, a0 float64, n int, work []float64) ([3]float64, error) {
	cw := bufC[dbl](work)
	return out3[float64](func(q D, d E) I {
		return C.rm_aerobasic_lifting_line(dbl(aspectRatio), dbl(taper), dbl(alphaRoot), dbl(washout), dbl(a0), C.size_t(n), slicePtr(cw), C.size_t(len(cw)), q, d)
	})
}

// LiftingLineF32 is the float32 form of LiftingLine.
func LiftingLineF32(aspectRatio, taper, alphaRoot, washout, a0 float32, n int, work []float32) ([3]float32, error) {
	cw := bufC[flt](work)
	return out3[float32](func(q F, d E) I {
		return C.rm_aerobasic_lifting_line_f32(flt(aspectRatio), flt(taper), flt(alphaRoot), flt(washout), flt(a0), C.size_t(n), slicePtr(cw), C.size_t(len(cw)), q, d)
	})
}

// EllipticWing and EllipticWingF32 give the two elliptic-wing results.
func EllipticWing(aspectRatio, a0, alpha float64) ([2]float64, error) {
	return out2[float64](func(q D, d E) I { return C.rm_aerobasic_elliptic_wing(dbl(aspectRatio), dbl(a0), dbl(alpha), q, d) })
}

// EllipticWingF32 is the float32 form of EllipticWing.
func EllipticWingF32(aspectRatio, a0, alpha float32) ([2]float32, error) {
	return out2[float32](func(q F, d E) I { return C.rm_aerobasic_elliptic_wing_f32(flt(aspectRatio), flt(a0), flt(alpha), q, d) })
}

// Naca5Constants and Naca5ConstantsF32 give the two NACA 5-digit constants.
func Naca5Constants(designCl, p float64) ([2]float64, error) {
	return out2[float64](func(q D, d E) I { return C.rm_aerobasic_naca5_constants(dbl(designCl), dbl(p), q, d) })
}

// Naca5ConstantsF32 is the float32 form of Naca5Constants.
func Naca5ConstantsF32(designCl, p float32) ([2]float32, error) {
	return out2[float32](func(q F, d E) I { return C.rm_aerobasic_naca5_constants_f32(flt(designCl), flt(p), q, d) })
}

// Naca5Camber and Naca5CamberF32 give the camber and the slope at x.
func Naca5Camber(designCl, p, x float64) ([2]float64, error) {
	return out2[float64](func(q D, d E) I { return C.rm_aerobasic_naca5_camber(dbl(designCl), dbl(p), dbl(x), q, d) })
}

// Naca5CamberF32 is the float32 form of Naca5Camber.
func Naca5CamberF32(designCl, p, x float32) ([2]float32, error) {
	return out2[float32](func(q F, d E) I { return C.rm_aerobasic_naca5_camber_f32(flt(designCl), flt(p), flt(x), q, d) })
}

// Naca5Surface and Naca5SurfaceF32 give xu, yu, xl and yl at x.
func Naca5Surface(designCl, p, t, x float64, te edge) ([4]float64, error) {
	return out4[float64](func(q D, d E) I {
		return C.rm_aerobasic_naca5_surface(dbl(designCl), dbl(p), dbl(t), dbl(x), C.int32_t(te), q, d)
	})
}

// Naca5SurfaceF32 is the float32 form of Naca5Surface.
func Naca5SurfaceF32(designCl, p, t, x float32, te edge) ([4]float32, error) {
	return out4[float32](func(q F, d E) I {
		return C.rm_aerobasic_naca5_surface_f32(flt(designCl), flt(p), flt(t), flt(x), C.int32_t(te), q, d)
	})
}

// ThinNaca4 and ThinNaca4F32 give the four thin-airfoil results.
func ThinNaca4(m, p, alpha float64) ([4]float64, error) {
	return out4[float64](func(q D, d E) I { return C.rm_aerobasic_thin_naca4(dbl(m), dbl(p), dbl(alpha), q, d) })
}

// ThinNaca4F32 is the float32 form of ThinNaca4.
func ThinNaca4F32(m, p, alpha float32) ([4]float32, error) {
	return out4[float32](func(q F, d E) I { return C.rm_aerobasic_thin_naca4_f32(flt(m), flt(p), flt(alpha), q, d) })
}

// ThinNaca4Fourier and ThinNaca4FourierF32 give Fourier coefficient k.
func ThinNaca4Fourier(m, p float64, k uint32) (float64, error) {
	return out1[float64](func(q D, d E) I { return C.rm_aerobasic_thin_naca4_fourier(dbl(m), dbl(p), C.uint32_t(k), q, d) })
}

// ThinNaca4FourierF32 is the float32 form of ThinNaca4Fourier.
func ThinNaca4FourierF32(m, p float32, k uint32) (float32, error) {
	return out1[float32](func(q F, d E) I { return C.rm_aerobasic_thin_naca4_fourier_f32(flt(m), flt(p), C.uint32_t(k), q, d) })
}

// Vlm and VlmF32 give the vortex-lattice lift and induced drag; work needs n*(n+1) values.
func Vlm(aspectRatio, taper, sweep, alpha float64, n int, work []float64) ([2]float64, error) {
	cw := bufC[dbl](work)
	return out2[float64](func(q D, d E) I {
		return C.rm_aerobasic_vlm(dbl(aspectRatio), dbl(taper), dbl(sweep), dbl(alpha), C.size_t(n), slicePtr(cw), C.size_t(len(cw)), q, d)
	})
}

// VlmF32 is the float32 form of Vlm.
func VlmF32(aspectRatio, taper, sweep, alpha float32, n int, work []float32) ([2]float32, error) {
	cw := bufC[flt](work)
	return out2[float32](func(q F, d E) I {
		return C.rm_aerobasic_vlm_f32(flt(aspectRatio), flt(taper), flt(sweep), flt(alpha), C.size_t(n), slicePtr(cw), C.size_t(len(cw)), q, d)
	})
}

// SolveDense and SolveDenseF32 solve the augmented n by n+1 matrix a; the solution is in the last column.
func SolveDense(a []float64, n int) error {
	return solved[dbl](a, n, func(ca, q D, d E) I {
		return C.rm_aerobasic_solve_dense(ca, C.size_t(len(a)), C.size_t(n), q, d)
	})
}

// SolveDenseF32 is the float32 form of SolveDense.
func SolveDenseF32(a []float32, n int) error {
	return solved[flt](a, n, func(ca, q F, d E) I {
		return C.rm_aerobasic_solve_dense_f32(ca, C.size_t(len(a)), C.size_t(n), q, d)
	})
}

func solved[CVal, T realNum](a []T, n int, f func(*CVal, *CVal, *detail) I) error {
	ca := copyToC[CVal](a)
	sol := make([]CVal, max(n, 0))
	var d detail
	err := status(f(slicePtr(ca), slicePtr(sol), &d), &d)
	if err == nil {
		for i, v := range sol {
			a[i*(n+1)+n] = T(v)
		}
	}
	return err
}

// Naca4Nodes and Naca4NodesF32 write len(out) nodes of a NACA 4-digit section to out.
func Naca4Nodes(m, p, t float64, te edge, out [][2]float64) error {
	return runNodes[dbl](out, func(q D, d E) I {
		return C.rm_aerobasic_naca4_nodes(dbl(m), dbl(p), dbl(t), C.int32_t(te), q, C.size_t(len(out)), d)
	})
}

// Naca4NodesF32 is the float32 form of Naca4Nodes.
func Naca4NodesF32(m, p, t float32, te edge, out [][2]float32) error {
	return runNodes[flt](out, func(q F, d E) I {
		return C.rm_aerobasic_naca4_nodes_f32(flt(m), flt(p), flt(t), C.int32_t(te), q, C.size_t(len(out)), d)
	})
}

func runNodes[CVal, T realNum](out [][2]T, f func(*CVal, *detail) I) error {
	var co []CVal
	if out != nil {
		co = make([]CVal, 2*len(out))
	}
	var d detail
	err := status(f(slicePtr(co), &d), &d)
	if err == nil {
		for i := range out {
			out[i] = [2]T{T(co[2*i]), T(co[2*i+1])}
		}
	}
	return err
}

// HessSmith and HessSmithF32 solve the panel flow; work needs len(nodes)*(len(nodes)+1) values and cp len(nodes)-1.
func HessSmith(nodes [][2]float64, alpha float64, work, cp []float64) ([3]float64, error) {
	return runHess[dbl](nodes, work, cp, func(cn, cw, cc, q D, d E) I {
		return C.rm_aerobasic_hess_smith(cn, C.size_t(len(nodes)), dbl(alpha), cw, C.size_t(len(work)), cc, C.size_t(len(cp)), q, d)
	})
}

// HessSmithF32 is the float32 form of HessSmith.
func HessSmithF32(nodes [][2]float32, alpha float32, work, cp []float32) ([3]float32, error) {
	return runHess[flt](nodes, work, cp, func(cn, cw, cc, q F, d E) I {
		return C.rm_aerobasic_hess_smith_f32(cn, C.size_t(len(nodes)), flt(alpha), cw, C.size_t(len(work)), cc, C.size_t(len(cp)), q, d)
	})
}

func runHess[CVal, T realNum](nodes [][2]T, work, cp []T, f func(*CVal, *CVal, *CVal, *CVal, *detail) I) ([3]T, error) {
	cn := copyPairsToC[CVal](nodes)
	cw := bufC[CVal](work)
	cc := bufC[CVal](cp)
	res, err := out3[T](func(q *CVal, d *detail) I {
		return f(slicePtr(cn), slicePtr(cw), slicePtr(cc), q, d)
	})
	if err == nil {
		for i, v := range cc {
			cp[i] = T(v)
		}
	}
	return res, err
}
