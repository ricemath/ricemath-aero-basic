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
	return (*E)(unsafe.Pointer(unsafe.SliceData(s))) //nolint:gosec // the C boundary: Go and C layouts of float and double are equal
}

// run calls f with the C pointer of out and maps the status to an error.
func run[E, T any](out []T, f func(*E, *detail) C.int32_t) error {
	var d detail
	return status(f(ptr[E](out), &d), &d)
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

func solve[T float32 | float64, E any](a []T, n int, f func(*E, *E, *detail) C.int32_t) error {
	out := make([]T, max(n, 0))
	if err := run(out, func(o *E, d *detail) C.int32_t { return f(ptr[E](a), o, d) }); err != nil {
		return err
	}
	for i, v := range out {
		a[i*(n+1)+n] = v
	}
	return nil
}

// SolveDense solves the augmented n by n+1 matrix a; the solution is in the last column.
func SolveDense(a []float64, n int) error {
	return solve(a, n, func(ap, o *C.double, d *detail) C.int32_t {
		return C.rm_aerobasic_solve_dense(ap, C.size_t(len(a)), C.size_t(n), o, d)
	})
}

// SolveDenseF32 is SolveDense for float32.
func SolveDenseF32(a []float32, n int) error {
	return solve(a, n, func(ap, o *C.float, d *detail) C.int32_t {
		return C.rm_aerobasic_solve_dense_f32(ap, C.size_t(len(a)), C.size_t(n), o, d)
	})
}

// Naca4Thickness gives the half thickness of a NACA 4-digit section at x.
func Naca4Thickness(t, x float64, te edge) (v float64, err error) {
	var o [1]float64
	err = run(o[:], func(p *C.double, d *detail) C.int32_t {
		return C.rm_aerobasic_naca4_thickness(C.double(t), C.double(x), C.int32_t(te), p, d)
	})
	return o[0], err
}

// Naca4ThicknessF32 is Naca4Thickness for float32.
func Naca4ThicknessF32(t, x float32, te edge) (v float32, err error) {
	var o [1]float32
	err = run(o[:], func(p *C.float, d *detail) C.int32_t {
		return C.rm_aerobasic_naca4_thickness_f32(C.float(t), C.float(x), C.int32_t(te), p, d)
	})
	return o[0], err
}

// Naca4Camber gives the camber and the slope at x.
func Naca4Camber(m, p, x float64) (o [2]float64, err error) {
	err = run(o[:], func(q *C.double, d *detail) C.int32_t {
		return C.rm_aerobasic_naca4_camber(C.double(m), C.double(p), C.double(x), q, d)
	})
	return o, err
}

// Naca4CamberF32 is Naca4Camber for float32.
func Naca4CamberF32(m, p, x float32) (o [2]float32, err error) {
	err = run(o[:], func(q *C.float, d *detail) C.int32_t {
		return C.rm_aerobasic_naca4_camber_f32(C.float(m), C.float(p), C.float(x), q, d)
	})
	return o, err
}

// Naca4Surface gives xu, yu, xl and yl at x.
func Naca4Surface(m, p, t, x float64, te edge) (o [4]float64, err error) {
	err = run(o[:], func(q *C.double, d *detail) C.int32_t {
		return C.rm_aerobasic_naca4_surface(C.double(m), C.double(p), C.double(t), C.double(x), C.int32_t(te), q, d)
	})
	return o, err
}

// Naca4SurfaceF32 is Naca4Surface for float32.
func Naca4SurfaceF32(m, p, t, x float32, te edge) (o [4]float32, err error) {
	err = run(o[:], func(q *C.float, d *detail) C.int32_t {
		return C.rm_aerobasic_naca4_surface_f32(C.float(m), C.float(p), C.float(t), C.float(x), C.int32_t(te), q, d)
	})
	return o, err
}

// Naca4ThicknessMax gives the x and the value of the maximum thickness.
func Naca4ThicknessMax(t float64, te edge) (o [2]float64, err error) {
	err = run(o[:], func(q *C.double, d *detail) C.int32_t {
		return C.rm_aerobasic_naca4_thickness_max(C.double(t), C.int32_t(te), q, d)
	})
	return o, err
}

// Naca4ThicknessMaxF32 is Naca4ThicknessMax for float32.
func Naca4ThicknessMaxF32(t float32, te edge) (o [2]float32, err error) {
	err = run(o[:], func(q *C.float, d *detail) C.int32_t {
		return C.rm_aerobasic_naca4_thickness_max_f32(C.float(t), C.int32_t(te), q, d)
	})
	return o, err
}

// JoukowskiPoint gives the x and y of the mapped point.
func JoukowskiPoint(mux, muy, theta float64) (o [2]float64, err error) {
	err = run(o[:], func(q *C.double, d *detail) C.int32_t {
		return C.rm_aerobasic_joukowski_point(C.double(mux), C.double(muy), C.double(theta), q, d)
	})
	return o, err
}

// JoukowskiPointF32 is JoukowskiPoint for float32.
func JoukowskiPointF32(mux, muy, theta float32) (o [2]float32, err error) {
	err = run(o[:], func(q *C.float, d *detail) C.int32_t {
		return C.rm_aerobasic_joukowski_point_f32(C.float(mux), C.float(muy), C.float(theta), q, d)
	})
	return o, err
}

// JoukowskiLift gives the three lift values.
func JoukowskiLift(mux, muy, alpha float64) (o [3]float64, err error) {
	err = run(o[:], func(q *C.double, d *detail) C.int32_t {
		return C.rm_aerobasic_joukowski_lift(C.double(mux), C.double(muy), C.double(alpha), q, d)
	})
	return o, err
}

// JoukowskiLiftF32 is JoukowskiLift for float32.
func JoukowskiLiftF32(mux, muy, alpha float32) (o [3]float32, err error) {
	err = run(o[:], func(q *C.float, d *detail) C.int32_t {
		return C.rm_aerobasic_joukowski_lift_f32(C.float(mux), C.float(muy), C.float(alpha), q, d)
	})
	return o, err
}

// JoukowskiCp gives the pressure coefficient at theta.
func JoukowskiCp(mux, muy, alpha, theta float64) (v float64, err error) {
	var o [1]float64
	err = run(o[:], func(q *C.double, d *detail) C.int32_t {
		return C.rm_aerobasic_joukowski_cp(C.double(mux), C.double(muy), C.double(alpha), C.double(theta), q, d)
	})
	return o[0], err
}

// JoukowskiCpF32 is JoukowskiCp for float32.
func JoukowskiCpF32(mux, muy, alpha, theta float32) (v float32, err error) {
	var o [1]float32
	err = run(o[:], func(q *C.float, d *detail) C.int32_t {
		return C.rm_aerobasic_joukowski_cp_f32(C.float(mux), C.float(muy), C.float(alpha), C.float(theta), q, d)
	})
	return o[0], err
}

// LiftingLine gives the three lifting-line results; work needs n*(n+1) values.
func LiftingLine(aspectRatio, taper, alphaRoot, washout, a0 float64, n int, work []float64) (o [3]float64, err error) {
	err = run(o[:], func(q *C.double, d *detail) C.int32_t {
		return C.rm_aerobasic_lifting_line(C.double(aspectRatio), C.double(taper), C.double(alphaRoot), C.double(washout), C.double(a0),
			C.size_t(n), ptr[C.double](work), C.size_t(len(work)), q, d)
	})
	return o, err
}

// LiftingLineF32 is LiftingLine for float32.
func LiftingLineF32(aspectRatio, taper, alphaRoot, washout, a0 float32, n int, work []float32) (o [3]float32, err error) {
	err = run(o[:], func(q *C.float, d *detail) C.int32_t {
		return C.rm_aerobasic_lifting_line_f32(C.float(aspectRatio), C.float(taper), C.float(alphaRoot), C.float(washout), C.float(a0),
			C.size_t(n), ptr[C.float](work), C.size_t(len(work)), q, d)
	})
	return o, err
}

// EllipticWing gives the two elliptic-wing results.
func EllipticWing(aspectRatio, a0, alpha float64) (o [2]float64, err error) {
	err = run(o[:], func(q *C.double, d *detail) C.int32_t {
		return C.rm_aerobasic_elliptic_wing(C.double(aspectRatio), C.double(a0), C.double(alpha), q, d)
	})
	return o, err
}

// EllipticWingF32 is EllipticWing for float32.
func EllipticWingF32(aspectRatio, a0, alpha float32) (o [2]float32, err error) {
	err = run(o[:], func(q *C.float, d *detail) C.int32_t {
		return C.rm_aerobasic_elliptic_wing_f32(C.float(aspectRatio), C.float(a0), C.float(alpha), q, d)
	})
	return o, err
}

// Naca5Constants gives the two NACA 5-digit constants.
func Naca5Constants(designCl, p float64) (o [2]float64, err error) {
	err = run(o[:], func(q *C.double, d *detail) C.int32_t {
		return C.rm_aerobasic_naca5_constants(C.double(designCl), C.double(p), q, d)
	})
	return o, err
}

// Naca5ConstantsF32 is Naca5Constants for float32.
func Naca5ConstantsF32(designCl, p float32) (o [2]float32, err error) {
	err = run(o[:], func(q *C.float, d *detail) C.int32_t {
		return C.rm_aerobasic_naca5_constants_f32(C.float(designCl), C.float(p), q, d)
	})
	return o, err
}

// Naca5Camber gives the camber and the slope at x.
func Naca5Camber(designCl, p, x float64) (o [2]float64, err error) {
	err = run(o[:], func(q *C.double, d *detail) C.int32_t {
		return C.rm_aerobasic_naca5_camber(C.double(designCl), C.double(p), C.double(x), q, d)
	})
	return o, err
}

// Naca5CamberF32 is Naca5Camber for float32.
func Naca5CamberF32(designCl, p, x float32) (o [2]float32, err error) {
	err = run(o[:], func(q *C.float, d *detail) C.int32_t {
		return C.rm_aerobasic_naca5_camber_f32(C.float(designCl), C.float(p), C.float(x), q, d)
	})
	return o, err
}

// Naca5Surface gives xu, yu, xl and yl at x.
func Naca5Surface(designCl, p, t, x float64, te edge) (o [4]float64, err error) {
	err = run(o[:], func(q *C.double, d *detail) C.int32_t {
		return C.rm_aerobasic_naca5_surface(C.double(designCl), C.double(p), C.double(t), C.double(x), C.int32_t(te), q, d)
	})
	return o, err
}

// Naca5SurfaceF32 is Naca5Surface for float32.
func Naca5SurfaceF32(designCl, p, t, x float32, te edge) (o [4]float32, err error) {
	err = run(o[:], func(q *C.float, d *detail) C.int32_t {
		return C.rm_aerobasic_naca5_surface_f32(C.float(designCl), C.float(p), C.float(t), C.float(x), C.int32_t(te), q, d)
	})
	return o, err
}

// Naca4Nodes writes len(out) nodes of a NACA 4-digit section to out.
func Naca4Nodes(m, p, t float64, te edge, out [][2]float64) error {
	return run(out, func(q *C.double, d *detail) C.int32_t {
		return C.rm_aerobasic_naca4_nodes(C.double(m), C.double(p), C.double(t), C.int32_t(te), q, C.size_t(len(out)), d)
	})
}

// Naca4NodesF32 is Naca4Nodes for float32.
func Naca4NodesF32(m, p, t float32, te edge, out [][2]float32) error {
	return run(out, func(q *C.float, d *detail) C.int32_t {
		return C.rm_aerobasic_naca4_nodes_f32(C.float(m), C.float(p), C.float(t), C.int32_t(te), q, C.size_t(len(out)), d)
	})
}

// HessSmith solves the panel flow; work needs len(nodes)*(len(nodes)+1) values and cp len(nodes)-1.
func HessSmith(nodes [][2]float64, alpha float64, work, cp []float64) (o [3]float64, err error) {
	err = run(o[:], func(q *C.double, d *detail) C.int32_t {
		return C.rm_aerobasic_hess_smith(ptr[C.double](nodes), C.size_t(len(nodes)), C.double(alpha),
			ptr[C.double](work), C.size_t(len(work)), ptr[C.double](cp), C.size_t(len(cp)), q, d)
	})
	return o, err
}

// HessSmithF32 is HessSmith for float32.
func HessSmithF32(nodes [][2]float32, alpha float32, work, cp []float32) (o [3]float32, err error) {
	err = run(o[:], func(q *C.float, d *detail) C.int32_t {
		return C.rm_aerobasic_hess_smith_f32(ptr[C.float](nodes), C.size_t(len(nodes)), C.float(alpha),
			ptr[C.float](work), C.size_t(len(work)), ptr[C.float](cp), C.size_t(len(cp)), q, d)
	})
	return o, err
}

// ThinNaca4 gives the four thin-airfoil results.
func ThinNaca4(m, p, alpha float64) (o [4]float64, err error) {
	err = run(o[:], func(q *C.double, d *detail) C.int32_t {
		return C.rm_aerobasic_thin_naca4(C.double(m), C.double(p), C.double(alpha), q, d)
	})
	return o, err
}

// ThinNaca4F32 is ThinNaca4 for float32.
func ThinNaca4F32(m, p, alpha float32) (o [4]float32, err error) {
	err = run(o[:], func(q *C.float, d *detail) C.int32_t {
		return C.rm_aerobasic_thin_naca4_f32(C.float(m), C.float(p), C.float(alpha), q, d)
	})
	return o, err
}

// ThinNaca4Fourier gives Fourier coefficient n.
func ThinNaca4Fourier(m, p float64, n uint32) (v float64, err error) {
	var o [1]float64
	err = run(o[:], func(q *C.double, d *detail) C.int32_t {
		return C.rm_aerobasic_thin_naca4_fourier(C.double(m), C.double(p), C.uint32_t(n), q, d)
	})
	return o[0], err
}

// ThinNaca4FourierF32 is ThinNaca4Fourier for float32.
func ThinNaca4FourierF32(m, p float32, n uint32) (v float32, err error) {
	var o [1]float32
	err = run(o[:], func(q *C.float, d *detail) C.int32_t {
		return C.rm_aerobasic_thin_naca4_fourier_f32(C.float(m), C.float(p), C.uint32_t(n), q, d)
	})
	return o[0], err
}

// Vlm gives the vortex-lattice lift and induced drag; work needs n*(n+1) values.
func Vlm(aspectRatio, taper, sweep, alpha float64, n int, work []float64) (o [2]float64, err error) {
	err = run(o[:], func(q *C.double, d *detail) C.int32_t {
		return C.rm_aerobasic_vlm(C.double(aspectRatio), C.double(taper), C.double(sweep), C.double(alpha),
			C.size_t(n), ptr[C.double](work), C.size_t(len(work)), q, d)
	})
	return o, err
}

// VlmF32 is Vlm for float32.
func VlmF32(aspectRatio, taper, sweep, alpha float32, n int, work []float32) (o [2]float32, err error) {
	err = run(o[:], func(q *C.float, d *detail) C.int32_t {
		return C.rm_aerobasic_vlm_f32(C.float(aspectRatio), C.float(taper), C.float(sweep), C.float(alpha),
			C.size_t(n), ptr[C.float](work), C.size_t(len(work)), q, d)
	})
	return o, err
}
