//go:build cgo

package aerobasiccgo

/*
#cgo CFLAGS: -I${SRCDIR}/../../capi/include
#cgo LDFLAGS: ${SRCDIR}/../../target/release/libricemath_aero_basic_capi.a -ldl -lpthread -lm
#include "ricemath_aerobasic.h"
*/
import "C"

import (
	"fmt"
	"unsafe"

	aerobasic "github.com/ricemath/ricemath-aero-basic/go"
)

type (
	detail = C.RmAerobasicErrorDetail
	edge   = aerobasic.TrailingEdge
)

// ptr gives the C pointer of the first value of s; an empty nil slice gives nil.
func ptr[E, T any](s []T) *E {
	return (*E)(unsafe.Pointer(unsafe.SliceData(s))) // the C boundary: Go and C layouts of float and double are equal
}

// run calls f with the C pointer of out and maps the status to an error.
func run[E, T any](out []T, f func(*E, *detail) C.int32_t) error {
	var d detail
	return status(f(ptr[E](out), &d), &d)
}

// out calls f with the C pointer of a new result o (an array or a scalar).
func out[A, E any](f func(*E, *detail) C.int32_t) (o A, err error) {
	var d detail
	err = status(f((*E)(unsafe.Pointer(&o)), &d), &d) // the C boundary: o has the layout of the C result array
	return o, err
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
func Naca4Thickness(t float64, x float64, te edge) (float64, error) {
	return out[float64](func(q *C.double, d *detail) C.int32_t {
		return C.rm_aerobasic_naca4_thickness(C.double(t), C.double(x), C.int32_t(te), q, d)
	})
}
func Naca4ThicknessF32(t float32, x float32, te edge) (float32, error) {
	return out[float32](func(q *C.float, d *detail) C.int32_t {
		return C.rm_aerobasic_naca4_thickness_f32(C.float(t), C.float(x), C.int32_t(te), q, d)
	})
}

// Naca4Camber and Naca4CamberF32 give the camber and the slope at x.
func Naca4Camber(m float64, p float64, x float64) ([2]float64, error) {
	return out[[2]float64](func(q *C.double, d *detail) C.int32_t {
		return C.rm_aerobasic_naca4_camber(C.double(m), C.double(p), C.double(x), q, d)
	})
}
func Naca4CamberF32(m float32, p float32, x float32) ([2]float32, error) {
	return out[[2]float32](func(q *C.float, d *detail) C.int32_t {
		return C.rm_aerobasic_naca4_camber_f32(C.float(m), C.float(p), C.float(x), q, d)
	})
}

// Naca4Surface and Naca4SurfaceF32 give xu, yu, xl and yl at x.
func Naca4Surface(m float64, p float64, t float64, x float64, te edge) ([4]float64, error) {
	return out[[4]float64](func(q *C.double, d *detail) C.int32_t {
		return C.rm_aerobasic_naca4_surface(C.double(m), C.double(p), C.double(t), C.double(x), C.int32_t(te), q, d)
	})
}
func Naca4SurfaceF32(m float32, p float32, t float32, x float32, te edge) ([4]float32, error) {
	return out[[4]float32](func(q *C.float, d *detail) C.int32_t {
		return C.rm_aerobasic_naca4_surface_f32(C.float(m), C.float(p), C.float(t), C.float(x), C.int32_t(te), q, d)
	})
}

// Naca4ThicknessMax and Naca4ThicknessMaxF32 give the x and the value of the maximum thickness.
func Naca4ThicknessMax(t float64, te edge) ([2]float64, error) {
	return out[[2]float64](func(q *C.double, d *detail) C.int32_t {
		return C.rm_aerobasic_naca4_thickness_max(C.double(t), C.int32_t(te), q, d)
	})
}
func Naca4ThicknessMaxF32(t float32, te edge) ([2]float32, error) {
	return out[[2]float32](func(q *C.float, d *detail) C.int32_t {
		return C.rm_aerobasic_naca4_thickness_max_f32(C.float(t), C.int32_t(te), q, d)
	})
}

// JoukowskiPoint and JoukowskiPointF32 give the x and y of the mapped point.
func JoukowskiPoint(mux float64, muy float64, theta float64) ([2]float64, error) {
	return out[[2]float64](func(q *C.double, d *detail) C.int32_t {
		return C.rm_aerobasic_joukowski_point(C.double(mux), C.double(muy), C.double(theta), q, d)
	})
}
func JoukowskiPointF32(mux float32, muy float32, theta float32) ([2]float32, error) {
	return out[[2]float32](func(q *C.float, d *detail) C.int32_t {
		return C.rm_aerobasic_joukowski_point_f32(C.float(mux), C.float(muy), C.float(theta), q, d)
	})
}

// JoukowskiLift and JoukowskiLiftF32 give the three lift values.
func JoukowskiLift(mux float64, muy float64, alpha float64) ([3]float64, error) {
	return out[[3]float64](func(q *C.double, d *detail) C.int32_t {
		return C.rm_aerobasic_joukowski_lift(C.double(mux), C.double(muy), C.double(alpha), q, d)
	})
}
func JoukowskiLiftF32(mux float32, muy float32, alpha float32) ([3]float32, error) {
	return out[[3]float32](func(q *C.float, d *detail) C.int32_t {
		return C.rm_aerobasic_joukowski_lift_f32(C.float(mux), C.float(muy), C.float(alpha), q, d)
	})
}

// JoukowskiCp and JoukowskiCpF32 give the pressure coefficient at theta.
func JoukowskiCp(mux float64, muy float64, alpha float64, theta float64) (float64, error) {
	return out[float64](func(q *C.double, d *detail) C.int32_t {
		return C.rm_aerobasic_joukowski_cp(C.double(mux), C.double(muy), C.double(alpha), C.double(theta), q, d)
	})
}
func JoukowskiCpF32(mux float32, muy float32, alpha float32, theta float32) (float32, error) {
	return out[float32](func(q *C.float, d *detail) C.int32_t {
		return C.rm_aerobasic_joukowski_cp_f32(C.float(mux), C.float(muy), C.float(alpha), C.float(theta), q, d)
	})
}

// LiftingLine and LiftingLineF32 give the three lifting-line results; work needs n*(n+1) values.
func LiftingLine(aspectRatio float64, taper float64, alphaRoot float64, washout float64, a0 float64, n int, work []float64) ([3]float64, error) {
	return out[[3]float64](func(q *C.double, d *detail) C.int32_t {
		return C.rm_aerobasic_lifting_line(C.double(aspectRatio), C.double(taper), C.double(alphaRoot), C.double(washout), C.double(a0), C.size_t(n), ptr[C.double](work), C.size_t(len(work)), q, d)
	})
}
func LiftingLineF32(aspectRatio float32, taper float32, alphaRoot float32, washout float32, a0 float32, n int, work []float32) ([3]float32, error) {
	return out[[3]float32](func(q *C.float, d *detail) C.int32_t {
		return C.rm_aerobasic_lifting_line_f32(C.float(aspectRatio), C.float(taper), C.float(alphaRoot), C.float(washout), C.float(a0), C.size_t(n), ptr[C.float](work), C.size_t(len(work)), q, d)
	})
}

// EllipticWing and EllipticWingF32 give the two elliptic-wing results.
func EllipticWing(aspectRatio float64, a0 float64, alpha float64) ([2]float64, error) {
	return out[[2]float64](func(q *C.double, d *detail) C.int32_t {
		return C.rm_aerobasic_elliptic_wing(C.double(aspectRatio), C.double(a0), C.double(alpha), q, d)
	})
}
func EllipticWingF32(aspectRatio float32, a0 float32, alpha float32) ([2]float32, error) {
	return out[[2]float32](func(q *C.float, d *detail) C.int32_t {
		return C.rm_aerobasic_elliptic_wing_f32(C.float(aspectRatio), C.float(a0), C.float(alpha), q, d)
	})
}

// Naca5Constants and Naca5ConstantsF32 give the two NACA 5-digit constants.
func Naca5Constants(designCl float64, p float64) ([2]float64, error) {
	return out[[2]float64](func(q *C.double, d *detail) C.int32_t {
		return C.rm_aerobasic_naca5_constants(C.double(designCl), C.double(p), q, d)
	})
}
func Naca5ConstantsF32(designCl float32, p float32) ([2]float32, error) {
	return out[[2]float32](func(q *C.float, d *detail) C.int32_t {
		return C.rm_aerobasic_naca5_constants_f32(C.float(designCl), C.float(p), q, d)
	})
}

// Naca5Camber and Naca5CamberF32 give the camber and the slope at x.
func Naca5Camber(designCl float64, p float64, x float64) ([2]float64, error) {
	return out[[2]float64](func(q *C.double, d *detail) C.int32_t {
		return C.rm_aerobasic_naca5_camber(C.double(designCl), C.double(p), C.double(x), q, d)
	})
}
func Naca5CamberF32(designCl float32, p float32, x float32) ([2]float32, error) {
	return out[[2]float32](func(q *C.float, d *detail) C.int32_t {
		return C.rm_aerobasic_naca5_camber_f32(C.float(designCl), C.float(p), C.float(x), q, d)
	})
}

// Naca5Surface and Naca5SurfaceF32 give xu, yu, xl and yl at x.
func Naca5Surface(designCl float64, p float64, t float64, x float64, te edge) ([4]float64, error) {
	return out[[4]float64](func(q *C.double, d *detail) C.int32_t {
		return C.rm_aerobasic_naca5_surface(C.double(designCl), C.double(p), C.double(t), C.double(x), C.int32_t(te), q, d)
	})
}
func Naca5SurfaceF32(designCl float32, p float32, t float32, x float32, te edge) ([4]float32, error) {
	return out[[4]float32](func(q *C.float, d *detail) C.int32_t {
		return C.rm_aerobasic_naca5_surface_f32(C.float(designCl), C.float(p), C.float(t), C.float(x), C.int32_t(te), q, d)
	})
}

// ThinNaca4 and ThinNaca4F32 give the four thin-airfoil results.
func ThinNaca4(m float64, p float64, alpha float64) ([4]float64, error) {
	return out[[4]float64](func(q *C.double, d *detail) C.int32_t {
		return C.rm_aerobasic_thin_naca4(C.double(m), C.double(p), C.double(alpha), q, d)
	})
}
func ThinNaca4F32(m float32, p float32, alpha float32) ([4]float32, error) {
	return out[[4]float32](func(q *C.float, d *detail) C.int32_t {
		return C.rm_aerobasic_thin_naca4_f32(C.float(m), C.float(p), C.float(alpha), q, d)
	})
}

// ThinNaca4Fourier and ThinNaca4FourierF32 give Fourier coefficient k.
func ThinNaca4Fourier(m float64, p float64, k uint32) (float64, error) {
	return out[float64](func(q *C.double, d *detail) C.int32_t {
		return C.rm_aerobasic_thin_naca4_fourier(C.double(m), C.double(p), C.uint32_t(k), q, d)
	})
}
func ThinNaca4FourierF32(m float32, p float32, k uint32) (float32, error) {
	return out[float32](func(q *C.float, d *detail) C.int32_t {
		return C.rm_aerobasic_thin_naca4_fourier_f32(C.float(m), C.float(p), C.uint32_t(k), q, d)
	})
}

// Vlm and VlmF32 give the vortex-lattice lift and induced drag; work needs n*(n+1) values.
func Vlm(aspectRatio float64, taper float64, sweep float64, alpha float64, n int, work []float64) ([2]float64, error) {
	return out[[2]float64](func(q *C.double, d *detail) C.int32_t {
		return C.rm_aerobasic_vlm(C.double(aspectRatio), C.double(taper), C.double(sweep), C.double(alpha), C.size_t(n), ptr[C.double](work), C.size_t(len(work)), q, d)
	})
}
func VlmF32(aspectRatio float32, taper float32, sweep float32, alpha float32, n int, work []float32) ([2]float32, error) {
	return out[[2]float32](func(q *C.float, d *detail) C.int32_t {
		return C.rm_aerobasic_vlm_f32(C.float(aspectRatio), C.float(taper), C.float(sweep), C.float(alpha), C.size_t(n), ptr[C.float](work), C.size_t(len(work)), q, d)
	})
}

// SolveDense and SolveDenseF32 solve the augmented n by n+1 matrix a; the solution is in the last column.
func SolveDense(a []float64, n int) error {
	sol := make([]float64, max(n, 0))
	return solved(a, sol, n, func(q *C.double, d *detail) C.int32_t {
		return C.rm_aerobasic_solve_dense(ptr[C.double](a), C.size_t(len(a)), C.size_t(n), q, d)
	})
}
func SolveDenseF32(a []float32, n int) error {
	sol := make([]float32, max(n, 0))
	return solved(a, sol, n, func(q *C.float, d *detail) C.int32_t {
		return C.rm_aerobasic_solve_dense_f32(ptr[C.float](a), C.size_t(len(a)), C.size_t(n), q, d)
	})
}

func solved[E, T any](a, sol []T, n int, f func(*E, *detail) C.int32_t) error {
	err := run(sol, f)
	if err == nil {
		for i := range sol {
			a[i*(n+1)+n] = sol[i]
		}
	}
	return err
}

// Naca4Nodes and Naca4NodesF32 write len(out) nodes of a NACA 4-digit section to out.
func Naca4Nodes(m, p, t float64, te edge, out [][2]float64) error {
	return run(out, func(q *C.double, d *detail) C.int32_t {
		return C.rm_aerobasic_naca4_nodes(C.double(m), C.double(p), C.double(t), C.int32_t(te), q, C.size_t(len(out)), d)
	})
}
func Naca4NodesF32(m, p, t float32, te edge, out [][2]float32) error {
	return run(out, func(q *C.float, d *detail) C.int32_t {
		return C.rm_aerobasic_naca4_nodes_f32(C.float(m), C.float(p), C.float(t), C.int32_t(te), q, C.size_t(len(out)), d)
	})
}

// HessSmith and HessSmithF32 solve the panel flow; work needs len(nodes)*(len(nodes)+1) values and cp len(nodes)-1.
func HessSmith(nodes [][2]float64, alpha float64, work, cp []float64) ([3]float64, error) {
	return out[[3]float64](func(q *C.double, d *detail) C.int32_t {
		return C.rm_aerobasic_hess_smith(ptr[C.double](nodes), C.size_t(len(nodes)), C.double(alpha), ptr[C.double](work), C.size_t(len(work)), ptr[C.double](cp), C.size_t(len(cp)), q, d)
	})
}
func HessSmithF32(nodes [][2]float32, alpha float32, work, cp []float32) ([3]float32, error) {
	return out[[3]float32](func(q *C.float, d *detail) C.int32_t {
		return C.rm_aerobasic_hess_smith_f32(ptr[C.float](nodes), C.size_t(len(nodes)), C.float(alpha), ptr[C.float](work), C.size_t(len(work)), ptr[C.float](cp), C.size_t(len(cp)), q, d)
	})
}
