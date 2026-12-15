package aerobasic

import (
	"errors"
	"strconv"
)

// Sentinels for errors.Is; one for each variant of the Rust Error.
var (
	ErrInvalidInput = errors.New("invalid input")
	ErrNotFinite    = errors.New("the result is not finite in the type")
	ErrNotConverged = errors.New("no convergence")
	ErrSingular     = errors.New("the linear system is singular")
)

// InvalidInputError says that an input is not valid.
type InvalidInputError struct {
	Name   string
	Reason string
}

// Error gives the text of the Rust Display.
func (e *InvalidInputError) Error() string {
	return "invalid input " + e.Name + ": " + e.Reason
}

// Is reports whether target is ErrInvalidInput.
func (e *InvalidInputError) Is(target error) bool { return target == ErrInvalidInput }

// NotFiniteError says that a result is not finite in the type.
type NotFiniteError struct{}

// Error gives the text of the Rust Display.
func (e *NotFiniteError) Error() string { return "the result is not finite in the type" }

// Is reports whether target is ErrNotFinite.
func (e *NotFiniteError) Is(target error) bool { return target == ErrNotFinite }

// NotConvergedError says that a root search did not end.
type NotConvergedError struct {
	Steps uint32
}

// Error gives the text of the Rust Display.
func (e *NotConvergedError) Error() string {
	return "no convergence after " + strconv.FormatUint(uint64(e.Steps), 10) + " steps"
}

// Is reports whether target is ErrNotConverged.
func (e *NotConvergedError) Is(target error) bool { return target == ErrNotConverged }

// SingularError says that a linear system has no unique solution.
type SingularError struct{}

// Error gives the text of the Rust Display.
func (e *SingularError) Error() string { return "the linear system is singular" }

// Is reports whether target is ErrSingular.
func (e *SingularError) Is(target error) bool { return target == ErrSingular }
