Feature: MATLAB accepts measured inputs
  Scenario: Plain MATLAB calls remain unchanged
    Given the plain MATLAB API and valid numbers
    When every in-scope function runs through MEX with numeric and invalid inputs
    Then signatures, types, result bits and errors equal the plain results and no struct is inspected

  Scenario: MATLAB measured calls match the reference
    Given tests/data/uncertain_reference.tsv
    When each applicable function receives scalar measured structs and mixed numbers
    Then nominal bits match the plain call and std_dev and gradient agree with the reference

  Scenario: MATLAB rejects invalid measured inputs
    Given a struct array, a negative, infinite or NaN deviation, or an invalid nominal point
    When the MEX gateway runs
    Then it rejects the array, names std_dev, or keeps the core error reason

  Scenario: MATLAB reports input limits
    Given an in-range input whose two-deviation interval leaves its range
    When the function runs
    Then the full result returns and warning gets the near_limit identifier and the input name

  Scenario: MATLAB preserves corner uncertainty
    Given nearby seams including simultaneous seams
    When the core classifies a corner
    Then MATLAB warns and returns a finite result, also with zero deviations

  Scenario: MATLAB reports unavailable outputs
    Given a nearby jump
    When the function runs
    Then affected outputs are NaN with a reason in unavailable and losing every output raises an error

  Scenario: MATLAB page explains measured calls
    Given docs/matlab.md
    When its examples and section order are checked
    Then the plain call comes first and the measured section states independence, correlation and the handle limit

  Scenario: All aerobasic bindings pass the repository gate
    Given the combined head
    When tools/gate.sh runs offline
    Then the gate runs the MATLAB generator check and the Octave tests
