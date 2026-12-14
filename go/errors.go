package aerobasic

import (
	"errors"
	"fmt"
)

// Error categories are matched by errors.Is, including through wrapping.
var (
	ErrInvalidInput = errors.New("invalid input")
	ErrNotFinite    = errors.New("the result is not finite in the type")
	ErrNotConverged = errors.New("no convergence")
	ErrSingular     = errors.New("the linear system is singular")
)

// InvalidInputError describes an argument outside its domain.
type InvalidInputError struct{ Name, Reason string }

func (e *InvalidInputError) Error() string {
	return fmt.Sprintf("invalid input %s: %s", e.Name, e.Reason)
}

// Is reports whether target is ErrInvalidInput.
func (e *InvalidInputError) Is(target error) bool { return target == ErrInvalidInput }

// NotFiniteError indicates a result that is not finite in its type.
type NotFiniteError struct{}

func (e *NotFiniteError) Error() string { return ErrNotFinite.Error() }

// Is reports whether target is ErrNotFinite.
func (e *NotFiniteError) Is(target error) bool { return target == ErrNotFinite }

// NotConvergedError records the steps made before a search stopped.
type NotConvergedError struct{ Steps uint32 }

func (e *NotConvergedError) Error() string {
	return fmt.Sprintf("no convergence after %d steps", e.Steps)
}

// Is reports whether target is ErrNotConverged.
func (e *NotConvergedError) Is(target error) bool { return target == ErrNotConverged }

// SingularError indicates a linear system without a unique solution.
type SingularError struct{}

func (e *SingularError) Error() string { return ErrSingular.Error() }

// Is reports whether target is ErrSingular.
func (e *SingularError) Is(target error) bool { return target == ErrSingular }
