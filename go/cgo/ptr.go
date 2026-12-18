//go:build cgo

package aerobasiccgo

import "unsafe"

// ptr gives the C pointer of the first value of s; an empty nil slice gives nil.
func ptr[E, T any](s []T) *E {
	return (*E)(unsafe.Pointer(unsafe.SliceData(s))) // the C boundary: Go and C layouts of float and double are equal
}

// addr gives the C pointer of v.
func addr[E, A any](v *A) *E {
	return (*E)(unsafe.Pointer(v)) // the C boundary: v has the layout of the C result array or scalar
}
