# Methods: uncertain

A `Measured<T>` holds a value and a standard deviation in the unit of the value. The type has two private fields; these
functions are its constructors and accessors.

## Measured::new

**Definition.** Stores `value` and `std_dev`. The value is not checked here: the function that receives the number checks
its range. The standard deviation must be finite and not negative; otherwise the result is `UncertainError::BadStdDev`.

## Measured::exact

**Definition.** Stores `value` with the standard deviation 0. It cannot fail.

## Measured::value

**Definition.** Returns the stored value (a copy).

## Measured::std_dev

**Definition.** Returns the stored standard deviation (a copy).
